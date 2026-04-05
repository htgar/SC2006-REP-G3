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

const KALLANG_COORDS = { lat: 1.3028, lng: 103.8752 }; // Stadium Boulevard, Kallang Sports Hub

const MONTH_MAP: Record<string, number> = {
  jan: 0, feb: 1, mar: 2, apr: 3, may: 4, jun: 5,
  jul: 6, aug: 7, sep: 8, oct: 9, nov: 10, dec: 11,
};

function stripHtml(value: string): string {
  return value
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&nbsp;/g, ' ')
    .replace(/&#(\d+);/g, (_, code) => String.fromCharCode(Number(code)))
    .replace(/\s+/g, ' ')
    .trim();
}

function parseDateText(value: string): Date | null {
  if (!value) return null;
  const cleaned = value.replace(/&amp;/g, '&').replace(/\s+/g, ' ').trim();

  // For ranges like "24 Jan 2026, Saturday - 12 Apr 2026, Sunday", take the first date
  const firstPart = cleaned.split(' - ')[0].trim();

  // Strip day-of-week suffix: "4 Apr 2026, Saturday" -> "4 Apr 2026"
  const withoutDayName = firstPart.replace(/,.*$/, '').trim();

  // For "11 & 12 Apr 2026", keep only the first day number: "11 Apr 2026"
  const normalized = withoutDayName.replace(/^(\d+)\s*&\s*\d+\s+/, '$1 ');

  const match = normalized.match(/^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})$/);
  if (!match) return null;
  const day = parseInt(match[1]);
  const month = MONTH_MAP[match[2].toLowerCase().slice(0, 3)];
  const year = parseInt(match[3]);
  if (month === undefined || isNaN(day) || isNaN(year)) return null;
  return new Date(Date.UTC(year, month, day, 0, 0, 0, 0));
}

/** Extract SGT show time from rendered page text, returns { hours, minutes } in SGT */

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

  // Check CULTURE first — concerts/tours often mention venues like "stadium" which would
  // otherwise trigger SPORTS. Music/entertainment keywords take priority.
  if (/\b(concert|music|orchestra|choir|dance|theatre|theater|art|festival|exhibition|comedy|film|musical|performance|opera|recital|gig|symphony|philharmonic|jazz|pop|rock|hip.hop|rap|indie|folk|classical|singer|band|artist|tour|show|showcase|live)\b/.test(text)) {
    return ActivityCategory.CULTURE;
  }

  // Sports: venue words like "stadium" removed; actual activity/event keywords only
  if (/\b(football|soccer|basketball|badminton|swim|swimming|marathon|athlet|sport|tennis|golf|rugby|hockey|cricket|volleyball|archery|boxing|wrestling|judo|karate|squash|fencing|esport|training|gym|fitness|tournament|championship|qualifier|league|run|cycling|bike|race|sprint|relay|triathlon)\b/.test(text)) {
    return ActivityCategory.SPORTS;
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
    // Phase 1: collect event listings via static fetch (fast)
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
          description: desc.slice(0, 1000),
          address: location.slice(0, 500) || 'Singapore',
          latitude: KALLANG_COORDS.lat,
          longitude: KALLANG_COORDS.lng,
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
