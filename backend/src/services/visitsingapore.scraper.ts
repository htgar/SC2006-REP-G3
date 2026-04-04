const VISIT_SINGAPORE_URL = 'https://www.visitsingapore.com/whats-happening/all-happenings/';

export type VisitSingaporeRecord = {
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

type VisitSingaporeCard = {
  cardTitle_t?: string;
  cardDescription_t?: string;
  ctaUrl?: string;
  eventStartDate?: string;
  eventEndDate?: string;
  eventFormattedDate?: string;
  cardPillCategory?: string[];
};

const SG_CENTER = { lat: 1.3521, lng: 103.8198 };

function decodeHtmlEntities(value: string): string {
  return value
    .replace(/&#34;/g, '"')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>');
}

function stripHtml(value?: string): string {
  if (!value) return '';
  return value
    .replace(/<br\s*\/?>(\s*)/gi, '\n')
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function parseDateMmDdYyyy(value?: string): Date | null {
  if (!value) return null;
  const match = value.match(/^(\d{2})-(\d{2})-(\d{4})$/);
  if (!match) return null;
  const month = Number(match[1]);
  const day = Number(match[2]);
  const year = Number(match[3]);
  const date = new Date(year, month - 1, day);
  return Number.isNaN(date.getTime()) ? null : date;
}

function toId(url: string, idx: number): string {
  try {
    const path = new URL(url).pathname;
    const slug = path.split('/').filter(Boolean).pop();
    return slug ? `visitsingapore:${slug}` : `visitsingapore:${idx}`;
  } catch {
    return `visitsingapore:${idx}`;
  }
}

export class VisitSingaporeScraperService {
  async scrapeEvents(maxEvents = 200): Promise<VisitSingaporeRecord[]> {
    const response = await fetch(VISIT_SINGAPORE_URL, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
        Accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
      },
      signal: AbortSignal.timeout(30000),
    });

    if (!response.ok) {
      throw new Error(`VisitSingapore returned ${response.status}: ${response.statusText}`);
    }

    const html = await response.text();
    const attrMatch = html.match(/<stb-event-and-festivals[^>]*aem-data='([\s\S]*?)'[^>]*>/i);
    if (!attrMatch) return [];

    const decoded = decodeHtmlEntities(attrMatch[1]);
    let payload: any;
    try {
      payload = JSON.parse(decoded);
    } catch {
      return [];
    }

    const cards = (payload?.cardmultifield || []) as VisitSingaporeCard[];
    const records: VisitSingaporeRecord[] = [];

    for (let i = 0; i < cards.length; i++) {
      const card = cards[i];
      const title = stripHtml(card.cardTitle_t).slice(0, 255);
      const descriptionParts = [
        stripHtml(card.cardDescription_t),
        card.eventFormattedDate ? `Dates: ${card.eventFormattedDate}` : '',
        card.cardPillCategory?.length ? `Categories: ${card.cardPillCategory.join(', ')}` : '',
      ].filter(Boolean);
      const description = descriptionParts.join('\n').slice(0, 1000) || 'Imported from VisitSingapore';
      const link = card.ctaUrl || VISIT_SINGAPORE_URL;
      const fullLink = link.startsWith('http') ? link : new URL(link, VISIT_SINGAPORE_URL).toString();

      if (!title) continue;

      records.push({
        externalId: toId(fullLink, i + 1),
        title,
        description,
        address: 'Singapore',
        latitude: SG_CENTER.lat,
        longitude: SG_CENTER.lng,
        externalLink: fullLink,
        startTime: parseDateMmDdYyyy(card.eventStartDate),
        endTime: parseDateMmDdYyyy(card.eventEndDate),
      });

      if (records.length >= maxEvents) break;
    }

    return records;
  }
}

export const visitSingaporeScraperService = new VisitSingaporeScraperService();
