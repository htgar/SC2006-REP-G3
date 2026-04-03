import { chromium } from 'playwright';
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

type DetailPayload = {
  title: string;
  description: string;
  dateText: string;
  venueText: string;
  ratingText: string;
  languageText: string;
  durationText: string;
  priceText: string;
};

const SG_CENTER = { lat: 1.3521, lng: 103.8198 };

function toDateOrNull(value?: string): Date | null {
  if (!value) return null;
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return null;
  return date;
}

function normalizeEventUrl(href: string): string {
  try {
    const parsed = new URL(href, CULTURE_PASS_BASE);
    parsed.searchParams.set('lang', 'en');
    return parsed.toString();
  } catch {
    return `${CULTURE_PASS_BASE}/events?lang=en`;
  }
}

function buildDescription(detail: DetailPayload): string {
  const parts: string[] = [];
  if (detail.description) parts.push(detail.description);
  if (detail.dateText) parts.push(`Dates: ${detail.dateText}`);
  if (detail.venueText) parts.push(`Venue: ${detail.venueText}`);
  if (detail.languageText) parts.push(`Language: ${detail.languageText}`);
  if (detail.durationText) parts.push(`Duration: ${detail.durationText}`);
  if (detail.ratingText) parts.push(`Rating: ${detail.ratingText}`);
  if (detail.priceText) parts.push(`Price: ${detail.priceText}`);

  if (parts.length === 0) {
    return 'Imported from SG Culture Pass';
  }

  return parts.join('\n').slice(0, 1000);
}

function slugFromHref(href: string): string {
  try {
    const url = new URL(href, CULTURE_PASS_BASE);
    const match = url.pathname.match(/^\/events\/([^/?#]+)/);
    return match?.[1]?.trim() || '';
  } catch {
    return '';
  }
}

function titleFromSlug(slug: string): string {
  const cleaned = slug
    .replace(/[_-]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  const titled = cleaned.replace(/\b\w/g, (c) => c.toUpperCase());
  return titled.length > 0 ? titled.slice(0, 255) : 'SG Culture Pass Event';
}

export class CulturePassScraperService {
  private async getEventLinks(maxEvents: number): Promise<Array<{ slug: string; url: string }>> {
    const response = await fetch(`${CULTURE_PASS_BASE}/sitemap.xml`, {
      headers: { Accept: 'application/xml,text/xml;q=0.9,*/*;q=0.8' },
      signal: AbortSignal.timeout(30000),
    });

    if (!response.ok) {
      throw new Error(`SG Culture Pass sitemap returned ${response.status}: ${response.statusText}`);
    }

    const xml = await response.text();
    const locMatches = [...xml.matchAll(/<loc>(.*?)<\/loc>/g)].map((m) => m[1]);
    const eventLinks = locMatches
      .filter((u) => u.includes('/events/'))
      .filter((u) => !u.includes('/events/undefined'));

    const uniqueBySlug = new Map<string, string>();
    for (const link of eventLinks) {
      const slug = slugFromHref(link);
      if (!slug) continue;
      if (!uniqueBySlug.has(slug)) uniqueBySlug.set(slug, normalizeEventUrl(link));
      if (uniqueBySlug.size >= maxEvents) break;
    }

    return [...uniqueBySlug.entries()].map(([slug, url]) => ({ slug, url }));
  }

  async scrapeEvents(maxEvents = config.culturePassMaxEvents): Promise<CulturePassRecord[]> {
    const links = await this.getEventLinks(maxEvents);
    if (links.length === 0) return [];

    if (!config.culturePassUsePlaywright) {
      return links.map(({ slug, url }) => ({
        externalId: `sgculturepass:${slug}`,
        title: titleFromSlug(slug),
        description: 'Imported from SG Culture Pass sitemap (metadata-limited due to source anti-bot protection).',
        address: 'Singapore',
        latitude: SG_CENTER.lat,
        longitude: SG_CENTER.lng,
        externalLink: url,
        startTime: null,
        endTime: null,
      }));
    }

    const browser = await chromium.launch({ headless: config.culturePassHeadless });
    const context = await browser.newContext({
      userAgent: 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
      locale: 'en-SG',
      timezoneId: 'Asia/Singapore',
    });

    const page = await context.newPage();
    const records: CulturePassRecord[] = [];

    try {
      for (const { slug, url } of links) {
        try {
          await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 60000 });
          await page.waitForTimeout(300);

          const detail = await page.evaluate<DetailPayload>(() => {
            const doc = (globalThis as any).document;
            const norm = (v: string | null | undefined) => (v || '').replace(/\s+/g, ' ').trim();
            const byLabel = (label: string) => {
              const h5 = (Array.from(doc.querySelectorAll('h5')) as any[])
                .find((el: any) => norm(el?.textContent).toLowerCase() === label.toLowerCase());
              if (!h5) return '';
              const sib = h5.nextElementSibling;
              return norm(sib?.textContent as string | undefined);
            };

            const title = norm(doc.querySelector('main p')?.textContent as string | undefined)
              || norm(doc.querySelector('h1,h2,h3')?.textContent as string | undefined);

            const description = (() => {
              const heading = (Array.from(doc.querySelectorAll('h4')) as any[])
                .find((el: any) => norm(el?.textContent).toLowerCase() === 'description');
              if (!heading) return '';
              const lines: string[] = [];
              let node: any = heading.nextElementSibling;
              while (node) {
                if (String(node.tagName || '').toLowerCase() === 'h4') break;
                const text = norm(node.textContent as string | undefined);
                if (text) lines.push(text);
                node = node.nextElementSibling;
              }
              return lines.join('\n').trim();
            })();

            const priceText = norm((Array.from(doc.querySelectorAll('p,span,div')) as any[])
              .find((el: any) => /from\s*\$\s*\d+/i.test(norm(el?.textContent)))?.textContent as string | undefined);

            return {
              title,
              description,
              dateText: byLabel('Dates'),
              venueText: byLabel('Location'),
              ratingText: byLabel('Rating'),
              languageText: byLabel('Language'),
              durationText: byLabel('Duration'),
              priceText,
            };
          });

          records.push({
            externalId: `sgculturepass:${slug}`,
            title: (detail.title || titleFromSlug(slug)).slice(0, 255),
            description: buildDescription(detail),
            address: (detail.venueText || 'Singapore').slice(0, 500),
            latitude: SG_CENTER.lat,
            longitude: SG_CENTER.lng,
            externalLink: url,
            startTime: toDateOrNull(detail.dateText),
            endTime: null,
          });
        } catch {
          records.push({
            externalId: `sgculturepass:${slug}`,
            title: titleFromSlug(slug),
            description: 'Imported from SG Culture Pass sitemap (metadata-limited due to source anti-bot protection).',
            address: 'Singapore',
            latitude: SG_CENTER.lat,
            longitude: SG_CENTER.lng,
            externalLink: url,
            startTime: null,
            endTime: null,
          });
        }

        if (records.length >= maxEvents) break;
      }
    } finally {
      await context.close();
      await browser.close();
    }

    return records;
  }
}

export const culturePassScraperService = new CulturePassScraperService();
