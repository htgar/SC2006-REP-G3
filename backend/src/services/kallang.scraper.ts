import { ActivityCategory } from '../types/prisma-enums';

const KALLANG_EVENTS_URL = 'https://www.thekallang.com.sg/events';

export type KallangRecord = {
  externalId: string;
  title: string;
  description: string;
  address: string;
  latitude: number;
  longitude: number;
  externalLink: string;
  startTime: Date | null;
  endTime: Date | null;
  category: ActivityCategory;
};

const SG_CENTER = { lat: 1.3521, lng: 103.8198 };

function stripHtml(value: string): string {
  return value
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function parseDateText(value: string): Date | null {
  if (!value) return null;
  const cleaned = value.replace(/\s+/g, ' ').trim();
  const firstChunk = cleaned.split('-')[0].split('&')[0].trim();
  const dt = new Date(firstChunk);
  return Number.isNaN(dt.getTime()) ? null : dt;
}

function makeId(url: string): string {
  try {
    const slug = new URL(url).pathname.split('/').filter(Boolean).pop();
    return `kallang:${slug || Buffer.from(url).toString('base64').slice(0, 12)}`;
  } catch {
    return `kallang:${Buffer.from(url).toString('base64').slice(0, 12)}`;
  }
}

function inferCategory(title: string, description: string): ActivityCategory {
  const text = `${title} ${description}`.toLowerCase();

  if (/\b(football|soccer|basketball|badminton|swim|swimming|marathon|athlet|sport|stadium|training|gym|fitness|tournament|cup|league|run|cycling|bike)\b/.test(text)) {
    return ActivityCategory.SPORTS;
  }

  if (/\b(concert|music|orchestra|choir|dance|theatre|theater|art|festival|exhibition|comedy|film|musical|performance)\b/.test(text)) {
    return ActivityCategory.CULTURE;
  }

  if (/\b(workshop|talk|seminar|conference|masterclass|course|lesson|bootcamp)\b/.test(text)) {
    return ActivityCategory.EDUCATION;
  }

  if (/\b(family|kids|children|child|youth)\b/.test(text)) {
    return ActivityCategory.FAMILY;
  }

  return ActivityCategory.OTHER;
}

export class KallangScraperService {
  async scrapeEvents(maxEvents = 120): Promise<KallangRecord[]> {
    const records: KallangRecord[] = [];

    for (let page = 0; records.length < maxEvents; page++) {
      const url = page === 0 ? KALLANG_EVENTS_URL : `${KALLANG_EVENTS_URL}?page=${page}`;
      const response = await fetch(url, {
        headers: {
          'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
          Accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        },
        signal: AbortSignal.timeout(30000),
      });

      if (!response.ok) {
        throw new Error(`TheKallang returned ${response.status}: ${response.statusText}`);
      }

      const html = await response.text();
      const cardMatches = [...html.matchAll(/<div class="event-card col-lg-4">([\s\S]*?)<\/div>\s*<\/div>\s*<\/div>/g)];
      if (cardMatches.length === 0) break;

      const before = records.length;
      for (const cardMatch of cardMatches) {
        const block = cardMatch[1];
        const href = block.match(/<a class="event-card__link" href="([^"]+)"/)?.[1] || '';
        const title = stripHtml(block.match(/<a class="event-card__title"[\s\S]*?>([\s\S]*?)<\/a>/)?.[1] || '');
        const location = stripHtml(block.match(/<div class="event-card__location">([\s\S]*?)<\/div>/)?.[1] || 'Singapore');
        const timeText = stripHtml(block.match(/<div class="event-card__time">([\s\S]*?)<\/div>/)?.[1] || '');
        const desc = stripHtml(block.match(/<div class="event-card__desc"[\s\S]*?>([\s\S]*?)<\/div>/)?.[1] || '');

        if (!href || !title) continue;
        const externalLink = href.startsWith('http') ? href : new URL(href, KALLANG_EVENTS_URL).toString();

        records.push({
          externalId: makeId(externalLink),
          title: title.slice(0, 255),
          description: (`${desc}${timeText ? `\nDates: ${timeText}` : ''}`).slice(0, 1000),
          address: location.slice(0, 500) || 'Singapore',
          latitude: SG_CENTER.lat,
          longitude: SG_CENTER.lng,
          externalLink,
          startTime: parseDateText(timeText),
          endTime: null,
          category: inferCategory(title, desc),
        });

        if (records.length >= maxEvents) break;
      }

      if (records.length === before) break;
    }

    const uniq = new Map<string, KallangRecord>();
    for (const r of records) {
      if (!uniq.has(r.externalId)) uniq.set(r.externalId, r);
    }
    return [...uniq.values()].slice(0, maxEvents);
  }
}

export const kallangScraperService = new KallangScraperService();