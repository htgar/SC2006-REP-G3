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
    const match = url.pathname.match(/^\/events\/([^/]+)$/);
    return match?.[1]?.trim() || '';
  } catch {
    return '';
  }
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
    const listUrl = `${CULTURE_PASS_BASE}/events?lang=en&sortBy=DateEarliestToLatest`;
    const slugs = new Map<string, string>();

    for (let p = 1; slugs.size < maxEvents; p++) {
      const pageUrl = `${listUrl}&page=${p}`;
      await page.goto(pageUrl, { waitUntil: 'domcontentloaded', timeout: 60000 });
      await page.waitForTimeout(250);

      const links = await page.evaluate(() => {
        const doc = (globalThis as any).document;
        const anchors = Array.from(doc.querySelectorAll('a[href^="/events/"]')) as any[];
        return anchors
          .map((a) => String(a?.getAttribute?.('href') || ''))
          .filter(Boolean);
      });

      const before = slugs.size;
      for (const href of links) {
        const slug = slugFromHref(href);
        if (!slug || slugs.has(slug)) continue;
        slugs.set(slug, normalizeEventUrl(href));
        if (slugs.size >= maxEvents) break;
      }

      if (slugs.size === before) break;
    }

    const records: CulturePassRecord[] = [];
    for (const [slug, externalLink] of slugs.entries()) {
      await page.goto(externalLink, { waitUntil: 'domcontentloaded', timeout: 60000 });
      await page.waitForTimeout(200);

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

      if (!detail.title) continue;

      records.push({
        externalId: `sgculturepass:${slug}`,
        title: detail.title.slice(0, 255),
        description: buildDescription(detail),
        address: (detail.venueText || 'Singapore').slice(0, 500),
        latitude: SG_CENTER.lat,
        longitude: SG_CENTER.lng,
        externalLink,
        startTime: toDateOrNull(detail.dateText),
        endTime: null,
      });

      if (records.length >= maxEvents) break;
      await page.waitForTimeout(150);
    }

    await context.close();
    await browser.close();

    return records;
  }
}

export const culturePassScraperService = new CulturePassScraperService();
