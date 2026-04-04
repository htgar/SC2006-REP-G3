const ESPLANADE_URL = 'https://www.esplanade.com/whats-on';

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

export class EsplanadeScraperService {
  async scrapeEvents(maxEvents = 120): Promise<EsplanadeRecord[]> {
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
