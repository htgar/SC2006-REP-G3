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
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return null;
  return date;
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

      return [...recordsById.values()];
    } finally {
      await context.close();
      await browser.close();
    }
  }
}

export const culturePassScraperService = new CulturePassScraperService();
