import { chromium, type Response } from 'playwright';
import { config } from '../config';

const CULTURE_PASS_BASE = 'https://www.sgculturepass.gov.sg';

export type CulturePassRecord = {
  externalId: string;
  title: string;
  description: string;
  address: string;
  latitude: number;
  longitude: number;
  externalLink: string;
  startTime: Date | null;
  endTime: Date | null;
};

type RawEvent = {
  documentId?: string;
  title?: string;
  description?: string;
  content?: string;
  url?: string;
  startDate?: string;
  endDate?: string;
  lastUpdated?: string;
  price?: number | string;
  categories?: string[];
  keywords?: string[];
  customFilter1?: string[];
  customFilter2?: string[];
  customFilter3?: string[];
  customFilter4?: string[];
  customFilter5?: string[];
  resultSource?: string;

  // fallback fields when source shape changes
  eventId?: string;
  id?: string;
  slug?: string;
  venue?: string;
  location?: string;
  address?: string;
  LAT?: number | string;
  LON?: number | string;
  lat?: number | string;
  lng?: number | string;
  eventDate?: string;
};

function parseSgLatLng(latRaw: unknown, lngRaw: unknown): { lat: number; lng: number } {
  const lat = Number(latRaw);
  const lng = Number(lngRaw);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
    return { lat: 1.3521, lng: 103.8198 };
  }
  if (lat < 1.1 || lat > 1.5 || lng < 103.5 || lng > 104.1) {
    return { lat: 1.3521, lng: 103.8198 };
  }
  return { lat, lng };
}

function toDateOrNull(value?: string): Date | null {
  if (!value) return null;
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return null;
  return date;
}

function extractVenueOrAddress(raw: RawEvent): string {
  if (raw.address) return String(raw.address).trim();
  if (raw.venue) return String(raw.venue).trim();
  if (raw.location) return String(raw.location).trim();

  const text = String(raw.content || '');
  const venueMatch = text.match(/\b(?:Venue|Location)\s*:\s*([^\n\r]+)/i);
  if (venueMatch?.[1]) return venueMatch[1].trim().slice(0, 500);

  return 'Singapore';
}

function buildDescription(raw: RawEvent): string {
  const base = String(raw.content || raw.description || 'Imported from SG Culture Pass').trim();
  const parts: string[] = [base];

  const price = raw.price;
  if (price !== undefined && price !== null && String(price).trim() !== '') {
    parts.push(`Price: ${price}`);
  }
  if (Array.isArray(raw.customFilter2) && raw.customFilter2.length > 0) {
    parts.push(`Language: ${raw.customFilter2.join(', ')}`);
  }
  if (Array.isArray(raw.customFilter3) && raw.customFilter3.length > 0) {
    parts.push(`Accessibility: ${raw.customFilter3.join(', ')}`);
  }
  if (Array.isArray(raw.categories) && raw.categories.length > 0) {
    parts.push(`Categories: ${raw.categories.join(', ')}`);
  }
  if (Array.isArray(raw.keywords) && raw.keywords.length > 0) {
    parts.push(`Keywords: ${raw.keywords.join(', ')}`);
  }

  return parts.join('\n').slice(0, 1000);
}

export class CulturePassScraperService {
  async scrapeEvents(maxEvents = config.culturePassMaxEvents): Promise<CulturePassRecord[]> {
    const browser = await chromium.launch({ headless: config.culturePassHeadless });
    const context = await browser.newContext({
      userAgent: 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
      locale: 'en-SG',
      timezoneId: 'Asia/Singapore',
    });

    const page = await context.newPage();
    await page.goto(`${CULTURE_PASS_BASE}/events?lang=en`, { waitUntil: 'domcontentloaded', timeout: 60000 });

    const sortEncoded = encodeURIComponent(JSON.stringify([
      { key: 'endDate', order: 'asc' },
      { key: 'startDate', order: 'desc' },
      { key: 'title', order: 'asc' },
    ]));

    const initial = await page.evaluate(async ({ sort }) => {
      const r = await fetch(`https://api.sgculturepass.gov.sg/v1/search?searchText=&page=1&pageSize=1&sort=${sort}`, {
        headers: { accept: 'application/json, text/plain, */*' },
      });
      const j: any = await r.json().catch(() => ({}));
      return {
        status: r.status,
        total: Number(j?.data?.totalNumberOfResults || 0),
      };
    }, { sort: sortEncoded });

    if (initial.status !== 200 || initial.total <= 0) {
      await context.close();
      await browser.close();
      return [];
    }

    const pageSize = 50;
    const pages = Math.max(1, Math.ceil(Math.min(initial.total, maxEvents) / pageSize));
    const collected: RawEvent[] = [];

    for (let p = 1; p <= pages; p++) {
      const batch = await page.evaluate(async ({ pageNum, size, sort }) => {
        const r = await fetch(`https://api.sgculturepass.gov.sg/v1/search?searchText=&page=${pageNum}&pageSize=${size}&sort=${sort}`, {
          headers: { accept: 'application/json, text/plain, */*' },
        });
        if (!r.ok) return [];
        const j: any = await r.json().catch(() => ({}));
        return Array.isArray(j?.data?.resultItems) ? j.data.resultItems : [];
      }, { pageNum: p, size: pageSize, sort: sortEncoded });

      for (const item of batch as RawEvent[]) {
        if (item && typeof item === 'object') collected.push(item);
        if (collected.length >= maxEvents) break;
      }
      if (collected.length >= maxEvents) break;
      await page.waitForTimeout(150);
    }

    const dedup = new Map<string, RawEvent>();
    for (const raw of collected) {
      const key = String(raw.documentId || raw.eventId || raw.id || raw.slug || raw.title || '').trim();
      if (!key) continue;
      if (!dedup.has(key)) dedup.set(key, raw);
      if (dedup.size >= maxEvents) break;
    }

    await context.close();
    await browser.close();

    const normalized: CulturePassRecord[] = [];
    for (const raw of dedup.values()) {
      const id = String(raw.documentId || raw.eventId || raw.id || raw.slug || raw.title || '').trim();
      const title = String(raw.title || '').trim();
      if (!id || !title) continue;

      const { lat, lng } = parseSgLatLng(raw.LAT ?? raw.lat, raw.LON ?? raw.lng);
      const slug = String(raw.slug || raw.documentId || raw.eventId || raw.id || '').trim();
      const externalLink = raw.url || (slug ? `${CULTURE_PASS_BASE}/events/${slug}` : `${CULTURE_PASS_BASE}/events`);

      normalized.push({
        externalId: `sgculturepass:${id}`,
        title: title.slice(0, 255),
        description: buildDescription(raw),
        address: extractVenueOrAddress(raw),
        latitude: lat,
        longitude: lng,
        externalLink,
        startTime: toDateOrNull(raw.startDate || raw.eventDate),
        endTime: toDateOrNull(raw.endDate),
      });
    }

    return normalized;
  }
}

export const culturePassScraperService = new CulturePassScraperService();
