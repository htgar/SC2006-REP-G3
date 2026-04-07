const ESPLANADE_URL = 'https://www.esplanade.com/whats-on';
const ESPLANADE_LISTING_URL = 'https://www.esplanade.com/sitecore/api/website/event/listing/view-by-event';
const ESPLANADE_PARENT_ID = 'd3a2e2b2054f4374b469a678b9405d13';
const ESPLANADE_DATASOURCE_ID = '1ca038b825df4b49ac3afcaf7889777d';
const ESPLANADE_PAGE_SIZE = 24;

export type EsplanadeRecord = {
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

const SG_CENTER = { lat: 1.2898, lng: 103.8553 };

function stripHtml(value: string): string {
  return value
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function toId(url: string, index: number): string {
  try {
    const slug = new URL(url).pathname.split('/').filter(Boolean).pop();
    return `esplanade:${slug || index}`;
  } catch {
    return `esplanade:${index}`;
  }
}

function parseDate(value: unknown): Date | null {
  if (typeof value !== 'string' || !value.trim()) return null;
  const dt = new Date(value);
  if (Number.isNaN(dt.getTime())) return null;
  // Esplanade API returns naive datetime strings (no timezone), which JS parses as UTC.
  // Subtract 8h to convert from SGT-as-UTC to proper UTC.
  if (!value.includes('Z') && !value.includes('+') && !value.match(/-\d{2}:\d{2}$/)) {
    return new Date(dt.getTime() - 8 * 60 * 60 * 1000);
  }
  return dt;
}

export class EsplanadeScraperService {
  private async scrapeFromListingApi(maxEvents: number): Promise<EsplanadeRecord[]> {
    const records: EsplanadeRecord[] = [];
    const seen = new Set<string>();

    for (let pageNumber = 1; records.length < maxEvents; pageNumber++) {
      const url = new URL(ESPLANADE_LISTING_URL);
      url.searchParams.set('languages', 'en');
      url.searchParams.set('pageSize', String(ESPLANADE_PAGE_SIZE));
      url.searchParams.set('pageNumber', String(pageNumber));
      url.searchParams.set('parentId', ESPLANADE_PARENT_ID);
      url.searchParams.set('datasourceId', ESPLANADE_DATASOURCE_ID);
      url.searchParams.set('eventType', 'ongoing');

      const response = await fetch(url.toString(), {
        headers: {
          'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
          Accept: 'application/json,text/plain,*/*',
        },
        signal: AbortSignal.timeout(30000),
      });

      if (!response.ok) {
        throw new Error(`Esplanade listing API returned ${response.status}: ${response.statusText}`);
      }

      const data = await response.json() as any;
      const listings = Array.isArray(data?.Listings) ? data.Listings : [];
      if (listings.length === 0) break;

      for (const listing of listings) {
        const title = stripHtml(String(listing?.PageData?.Title || '')).slice(0, 255);
        if (!title) continue;

        const pageUrl = String(listing?.PageData?.Url || '').trim();
        const externalLink = pageUrl
          ? new URL(pageUrl, ESPLANADE_URL).toString()
          : ESPLANADE_URL;
        const apiId = String(listing?.ItemId || '').trim();
        const id = apiId ? `esplanade:${apiId}` : toId(externalLink, records.length + 1);

        if (seen.has(id)) continue;
        seen.add(id);

        const description = stripHtml(String(listing?.PageData?.Description || ''));
        records.push({
          externalId: id,
          title,
          description: (description || 'Imported from Esplanade What\'s On listings.').slice(0, 1000),
          address: stripHtml(String(listing?.Venue || 'Esplanade, Singapore')).slice(0, 500) || 'Esplanade, Singapore',
          latitude: SG_CENTER.lat,
          longitude: SG_CENTER.lng,
          externalLink,
          startTime: parseDate(listing?.PerformanceStartDateTime || listing?.PerformanceStartDate),
          endTime: parseDate(listing?.PerformanceEndDateTime || listing?.PerformanceEndDate),
        });

        if (records.length >= maxEvents) break;
      }

      if (listings.length < ESPLANADE_PAGE_SIZE) break;
    }

    return records;
  }

  async scrapeEvents(maxEvents = 120): Promise<EsplanadeRecord[]> {
    try {
      const listingRecords = await this.scrapeFromListingApi(maxEvents);
      if (listingRecords.length > 0) return listingRecords;
    } catch (err: any) {
      console.warn(`[Esplanade] listing API scrape failed, falling back to HTML parse: ${err?.message || err}`);
    }

    const response = await fetch(ESPLANADE_URL, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
        Accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
      },
      signal: AbortSignal.timeout(30000),
    });

    if (!response.ok) {
      throw new Error(`Esplanade returned ${response.status}: ${response.statusText}`);
    }

    const html = await response.text();

    const anchorMatches = [...html.matchAll(/<a\s+[^>]*href="(\/whats-on\/[^"#?]+)[^>]*>([\s\S]*?)<\/a>/gi)];
    const records: EsplanadeRecord[] = [];
    const seen = new Set<string>();

    for (let i = 0; i < anchorMatches.length; i++) {
      const href = anchorMatches[i][1];
      const rawText = anchorMatches[i][2];
      const title = stripHtml(rawText).slice(0, 255);
      if (!title || title.length < 4) continue;

      const externalLink = new URL(href, ESPLANADE_URL).toString();
      const id = toId(externalLink, i + 1);
      if (seen.has(id)) continue;
      seen.add(id);

      records.push({
        externalId: id,
        title,
        description: 'Imported from Esplanade What\'s On listings.',
        address: 'Esplanade, Singapore',
        latitude: SG_CENTER.lat,
        longitude: SG_CENTER.lng,
        externalLink,
        startTime: null,
        endTime: null,
      });

      if (records.length >= maxEvents) break;
    }

    return records;
  }
}

export const esplanadeScraperService = new EsplanadeScraperService();