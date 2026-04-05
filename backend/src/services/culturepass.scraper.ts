import { chromium } from 'playwright';
import { config } from '../config';

const CULTURE_PASS_BASE = 'https://www.sgculturepass.gov.sg';
const LIST_URL = `${CULTURE_PASS_BASE}/events?lang=en&sortBy=DateEarliestToLatest`;
const SEARCH_API = 'https://api.sgculturepass.gov.sg/v1/search';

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

type SearchItem = {
  documentId: string;
  url: string;
  title: string;
  content?: string;
  description?: string;
  startDate?: string;
  endDate?: string;
  price?: number;
  keywords?: string[];
  categories?: string[];
  customFilter1?: string[];
  customFilter2?: string[];
  customFilter3?: string[];
};

const SG_CENTER = { lat: 1.3521, lng: 103.8198 };

function toDateOrNull(value?: string): Date | null {
  if (!value) return null;
  const ts = new Date(value);
  if (isNaN(ts.getTime())) return null;
  // Convert to SGT (UTC+8) to get the correct Singapore calendar date.
  // e.g. API returns "2026-04-17T16:00:00Z" (= SGT midnight Apr 18) → store as Apr 18 UTC midnight
  const SGT_MS = 8 * 60 * 60 * 1000;
  const sgt = new Date(ts.getTime() + SGT_MS);
  return new Date(Date.UTC(sgt.getUTCFullYear(), sgt.getUTCMonth(), sgt.getUTCDate(), 0, 0, 0, 0));
}

async function geocodeAddress(address: string): Promise<{ lat: number; lng: number; formattedAddress: string } | null> {
  if (!address) return null;
  const postalMatch = address.match(/\b(\d{6})\b/);
  const searchVal = postalMatch
    ? postalMatch[1]
    : address.replace(/#\S+\s*/g, '').replace(/Singapore/gi, '').replace(/\s*,\s*/g, ' ').trim();
  if (!searchVal) return null;
  try {
    const url = `https://www.onemap.gov.sg/api/common/elastic/search?searchVal=${encodeURIComponent(searchVal)}&returnGeom=Y&getAddrDetails=Y&pageNum=1`;
    const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
    if (!res.ok) return null;
    const data = await res.json() as any;
    const first = data?.results?.[0];
    if (!first?.LATITUDE || !first?.LONGITUDE) return null;
    const lat = parseFloat(first.LATITUDE);
    const lng = parseFloat(first.LONGITUDE);
    if (isNaN(lat) || isNaN(lng)) return null;
    // Build a readable address from OneMap fields
    const building = first.BUILDING && first.BUILDING !== 'NIL' ? first.BUILDING + ', ' : '';
    const blk = first.BLK_NO && first.BLK_NO !== 'NIL' ? first.BLK_NO + ' ' : '';
    const road = first.ROAD_NAME ? first.ROAD_NAME + ', ' : '';
    const postal = first.POSTAL ? 'Singapore ' + first.POSTAL : 'Singapore';
    const formattedAddress = (building + blk + road + postal).replace(/,\s*$/, '').trim();
    return { lat, lng, formattedAddress };
  } catch { return null; }
}

function normalizeEventUrl(url: string): string {
  try {
    const parsed = new URL(url, CULTURE_PASS_BASE);
    parsed.searchParams.set('lang', 'en');
    return parsed.toString();
  } catch {
    return `${CULTURE_PASS_BASE}/events?lang=en`;
  }
}

function uniqueNonEmpty(values: Array<string | undefined | null>): string[] {
  return [...new Set(values.map((v) => (v || '').trim()).filter(Boolean))];
}

function inferAddress(item: SearchItem): string {
  const text = `${item.content || ''} ${(item.description || '')}`;
  const venueLine = text.match(/venue\s*:\s*([^\n.]+)/i)?.[1]?.trim();
  if (venueLine) return venueLine.slice(0, 500);
  return 'Singapore';
}

function buildDescription(item: SearchItem): string {
  const parts: string[] = [];
  const body = uniqueNonEmpty([item.description, item.content]).join('\n');
  if (body) parts.push(body);

  const genres = uniqueNonEmpty([...(item.keywords || []), ...(item.categories || [])]);
  if (genres.length) parts.push(`Genres: ${genres.join(', ')}`);

  if (item.customFilter1?.length) parts.push(`Category: ${item.customFilter1.join(', ')}`);
  if (item.customFilter2?.length) parts.push(`Language: ${item.customFilter2.join(', ')}`);
  if (item.customFilter3?.length) parts.push(`Accessibility: ${item.customFilter3.join(', ')}`);
  if (typeof item.price === 'number') parts.push(`Price: From $${item.price}`);

  if (parts.length === 0) {
    return 'Imported from SG Culture Pass';
  }

  return parts.join('\n').slice(0, 1000);
}

export class CulturePassScraperService {
  async scrapeEvents(maxEvents = config.culturePassMaxEvents): Promise<CulturePassRecord[]> {
    const browser = await chromium.launch({ headless: config.culturePassHeadless });
    const context = await browser.newContext({
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
      locale: 'en-SG',
      timezoneId: 'Asia/Singapore',
    });

    const page = await context.newPage();

    try {
      await page.goto(LIST_URL, { waitUntil: 'networkidle', timeout: 90000 });

      const recordsById = new Map<string, CulturePassRecord>();
      const pageSize = 20;
      const sort = JSON.stringify([
        { key: 'endDate', order: 'asc' },
        { key: 'startDate', order: 'desc' },
        { key: 'title', order: 'asc' },
      ]);

      for (let pageNumber = 1; recordsById.size < maxEvents; pageNumber++) {
        const payload = await page.evaluate(async ({ apiUrl, pageNumberArg, pageSizeArg, sortArg }) => {
          const params = new URLSearchParams({
            searchText: '',
            page: String(pageNumberArg),
            pageSize: String(pageSizeArg),
            sort: sortArg,
          });
          const response = await fetch(`${apiUrl}?${params.toString()}`, {
            method: 'GET',
            credentials: 'include',
            headers: { Accept: 'application/json,text/plain,*/*' },
          });

          if (!response.ok) {
            throw new Error(`SG Culture Pass API returned ${response.status}`);
          }

          return response.json() as Promise<any>;
        }, {
          apiUrl: SEARCH_API,
          pageNumberArg: pageNumber,
          pageSizeArg: pageSize,
          sortArg: sort,
        });

        const items = (payload?.data?.resultItems || []) as SearchItem[];
        if (items.length === 0) break;

        for (const item of items) {
          if (!item?.documentId || recordsById.has(item.documentId)) continue;

          recordsById.set(item.documentId, {
            externalId: `sgculturepass:${item.documentId}`,
            title: (item.title || item.documentId).slice(0, 255),
            description: buildDescription(item),
            address: inferAddress(item),
            latitude: SG_CENTER.lat,
            longitude: SG_CENTER.lng,
            externalLink: normalizeEventUrl(item.url || `/events/${item.documentId}`),
            startTime: toDateOrNull(item.startDate),
            endTime: toDateOrNull(item.endDate),
          });

          if (recordsById.size >= maxEvents) break;
        }

        if (items.length < pageSize) break;
      }

      // Enrich records with venue info from detail pages
      for (const record of recordsById.values()) {
        try {
          await page.goto(record.externalLink, { waitUntil: 'networkidle', timeout: 40000 });
          await page.waitForTimeout(1500);

          const venueData = await page.evaluate(() => {
            const doc = (globalThis as any).document;
            let address = '';

            // Try JSON-LD structured data first
            const scripts = Array.from(doc.querySelectorAll('script[type="application/ld+json"]')) as any[];
            for (const script of scripts) {
              try {
                const data = JSON.parse((script as any).textContent || '{}');
                const item = Array.isArray(data) ? data[0] : data;
                if (item?.['@type'] === 'Event' || item?.location) {
                  const street = item.location?.address?.streetAddress || '';
                  const postal = item.location?.address?.postalCode || '';
                  const locality = item.location?.address?.addressLocality || '';
                  address = postal || [street, locality].filter(Boolean).join(', ');
                  if (address) break;
                }
              } catch { continue; }
            }

            // Fallback: extract 6-digit postal code from page body text
            // CulturePass venue listings always show "Singapore XXXXXX"
            if (!address) {
              const bodyText = (doc.body as any)?.textContent || '';
              const postalMatch = bodyText.match(/Singapore\s+(\d{6})/);
              if (postalMatch) address = postalMatch[1];
            }

            return { address };
          });

          if (venueData.address && venueData.address !== 'Singapore') {
            const geo = await geocodeAddress(venueData.address);
            if (geo) {
              record.address = geo.formattedAddress;
              record.latitude = geo.lat;
              record.longitude = geo.lng;
            }
          }
        } catch { /* keep default */ }
      }

      return [...recordsById.values()];
    } finally {
      await context.close();
      await browser.close();
    }
  }
}

export const culturePassScraperService = new CulturePassScraperService();
