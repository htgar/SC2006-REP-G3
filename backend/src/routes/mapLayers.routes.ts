/**
 * Map Layers Routes
 * Proxies and caches geospatial datasets from data.gov.sg for frontend map overlays.
 */
import { Router, Request, Response, NextFunction } from 'express';

const router = Router();

interface Cache { data: any; fetchedAt: number }
const CACHE_TTL = 24 * 60 * 60 * 1000;      // 24 hours — for static GeoJSON
const REALTIME_TTL = 10 * 60 * 1000;         // 10 minutes — for live weather data

const cache: Record<string, Cache> = {};

async function fetchGovGeoJson(datasetId: string): Promise<any> {
  const now = Date.now();
  if (cache[datasetId] && now - cache[datasetId].fetchedAt < CACHE_TTL) {
    return cache[datasetId].data;
  }

  // Step 1: obtain presigned S3 download URL from data.gov.sg
  const pollRes = await fetch(
    `https://api-open.data.gov.sg/v1/public/api/datasets/${datasetId}/poll-download`
  );
  if (!pollRes.ok) throw new Error(`data.gov.sg poll returned ${pollRes.status}`);
  const pollData = await pollRes.json() as any;
  const downloadUrl = pollData?.data?.url;
  if (!downloadUrl) throw new Error('No download URL returned from data.gov.sg');

  // Step 2: download the actual GeoJSON from S3
  const geoRes = await fetch(downloadUrl);
  if (!geoRes.ok) throw new Error(`GeoJSON download returned ${geoRes.status}`);
  const geoJson = await geoRes.json();

  cache[datasetId] = { data: geoJson, fetchedAt: now };
  return geoJson;
}

/**
 * GET /api/map-layers/cycling
 * Returns the Singapore cycling path network as GeoJSON.
 * Cached for 24 hours.
 */
router.get('/cycling', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const data = await fetchGovGeoJson('d_8f468b25193f64be8a16fa7d8f60f553');
    res.json(data);
  } catch (err) {
    next(err);
  }
});

/**
 * GET /api/map-layers/sportssg
 * Returns SportsSG / ActiveSG facility locations as GeoJSON.
 * Cached for 24 hours.
 */
router.get('/sportssg', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const data = await fetchGovGeoJson('d_9b87bab59d036a60fad2a91530e10773');
    res.json(data);
  } catch (err) {
    next(err);
  }
});

async function fetchRealtime(key: string, url: string): Promise<any> {
  const now = Date.now();
  if (cache[key] && now - cache[key].fetchedAt < REALTIME_TTL) return cache[key].data;
  const res = await fetch(url);
  if (!res.ok) throw new Error(`data.gov.sg returned ${res.status}`);
  const json = await res.json();
  cache[key] = { data: json, fetchedAt: now };
  return json;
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
    const value = json?.data?.records?.[0]?.index?.[0]?.value ?? null;
    res.json({ value });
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
