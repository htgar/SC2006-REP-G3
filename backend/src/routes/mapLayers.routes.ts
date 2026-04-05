/**
 * Map Layers Routes
 * Proxies and caches geospatial datasets from data.gov.sg for frontend map overlays.
 * Cache is persisted to disk so it survives server restarts and avoids 429s.
 */
import { Router, Request, Response, NextFunction } from 'express';
import fs from 'fs';
import path from 'path';

const router = Router();

const CACHE_TTL     = 24 * 60 * 60 * 1000;  // 24 hours — static GeoJSON
const REALTIME_TTL  = 10 * 60 * 1000;        // 10 minutes — live weather
const CACHE_DIR     = path.join(process.cwd(), '.map-cache');

if (!fs.existsSync(CACHE_DIR)) fs.mkdirSync(CACHE_DIR, { recursive: true });

interface Cache { data: any; fetchedAt: number }
// In-memory cache (fast path)
const memCache: Record<string, Cache> = {};

function diskPath(key: string) {
  return path.join(CACHE_DIR, `${key.replace(/[^a-z0-9_-]/gi, '_')}.json`);
}

function readDisk(key: string): Cache | null {
  try {
    const raw = fs.readFileSync(diskPath(key), 'utf8');
    return JSON.parse(raw) as Cache;
  } catch { return null; }
}

function writeDisk(key: string, entry: Cache) {
  try { fs.writeFileSync(diskPath(key), JSON.stringify(entry)); } catch {}
}

function getCache(key: string): Cache | null {
  return memCache[key] ?? readDisk(key);
}

function setCache(key: string, entry: Cache) {
  memCache[key] = entry;
  writeDisk(key, entry);
}

async function fetchGovGeoJson(datasetId: string): Promise<any> {
  const now = Date.now();
  const cached = getCache(datasetId);
  if (cached && now - cached.fetchedAt < CACHE_TTL) return cached.data;

  try {
    const pollRes = await fetch(
      `https://api-open.data.gov.sg/v1/public/api/datasets/${datasetId}/poll-download`
    );
    if (!pollRes.ok) {
      // On 429 or any error, return stale cache if available rather than failing
      if (cached) {
        console.warn(`[MapLayers] data.gov.sg returned ${pollRes.status} for ${datasetId} — serving stale cache`);
        return cached.data;
      }
      throw new Error(`data.gov.sg poll returned ${pollRes.status}`);
    }
    const pollData = await pollRes.json() as any;
    const downloadUrl = pollData?.data?.url;
    if (!downloadUrl) throw new Error('No download URL returned from data.gov.sg');

    const geoRes = await fetch(downloadUrl);
    if (!geoRes.ok) throw new Error(`GeoJSON download returned ${geoRes.status}`);
    const geoJson = await geoRes.json();

    setCache(datasetId, { data: geoJson, fetchedAt: now });
    return geoJson;
  } catch (err) {
    if (cached) {
      console.warn(`[MapLayers] Fetch failed for ${datasetId} — serving stale cache`);
      return cached.data;
    }
    throw err;
  }
}

router.get('/cycling', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    res.json(await fetchGovGeoJson('d_8f468b25193f64be8a16fa7d8f60f553'));
  } catch (err) { next(err); }
});

router.get('/sportssg', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    res.json(await fetchGovGeoJson('d_9b87bab59d036a60fad2a91530e10773'));
  } catch (err) { next(err); }
});

async function fetchRealtime(key: string, url: string): Promise<any> {
  const now = Date.now();
  const cached = getCache(key);
  if (cached && now - cached.fetchedAt < REALTIME_TTL) return cached.data;

  try {
    const res = await fetch(url);
    if (!res.ok) {
      if (cached) {
        console.warn(`[MapLayers] ${url} returned ${res.status} — serving stale cache`);
        return cached.data;
      }
      throw new Error(`data.gov.sg returned ${res.status}`);
    }
    const json = await res.json();
    setCache(key, { data: json, fetchedAt: now });
    return json;
  } catch (err) {
    if (cached) {
      console.warn(`[MapLayers] Fetch failed for ${key} — serving stale cache`);
      return cached.data;
    }
    throw err;
  }
}

router.get('/weather', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const json = await fetchRealtime('weather', 'https://api-open.data.gov.sg/v2/real-time/api/twenty-four-hr-forecast');
    res.json(json?.data?.records?.[0] ?? null);
  } catch (err) { next(err); }
});

router.get('/uv', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const json = await fetchRealtime('uv', 'https://api-open.data.gov.sg/v2/real-time/api/uv');
    res.json({ value: json?.data?.records?.[0]?.index?.[0]?.value ?? null });
  } catch (err) { next(err); }
});

router.get('/psi', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const json = await fetchRealtime('psi', 'https://api-open.data.gov.sg/v2/real-time/api/psi');
    const readings = json?.data?.items?.[0]?.readings;
    const regional = readings?.psi_twenty_four_hourly ?? readings?.psi_three_hourly ?? null;
    res.json({ regions: regional });
  } catch (err) { next(err); }
});

export default router;
