import { chromium } from 'playwright';
import { config } from '../config';

const EVENTBRITE_BASE = 'https://www.eventbrite.sg';
const SINGAPORE_EVENTS_URL = `${EVENTBRITE_BASE}/d/singapore--singapore/events/`;

export type EventbriteRecord = {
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

type EventData = {
  id: string;
  title: string;
  description: string;
  dateText: string;
  timeText: string;
  venueText: string;
  priceText: string;
  url: string;
};

const SG_CENTER = { lat: 1.3521, lng: 103.8198 };

function toDateTime(dateStr: string, timeStr?: string): Date | null {
  if (!dateStr) return null;

  try {
    // Parse Eventbrite date format: "Sat, Dec 14, 2024"
    const date = new Date(dateStr);
    if (Number.isNaN(date.getTime())) return null;

    // If time is provided, try to parse it
    if (timeStr) {
      const timeMatch = timeStr.match(/(\d{1,2}):(\d{2})\s*(AM|PM)?/i);
      if (timeMatch) {
        let hours = parseInt(timeMatch[1]);
        const minutes = parseInt(timeMatch[2]);
        const ampm = timeMatch[3]?.toUpperCase();

        if (ampm === 'PM' && hours < 12) hours += 12;
        if (ampm === 'AM' && hours === 12) hours = 0;

        date.setHours(hours, minutes, 0, 0);
      }
    }

    return date;
  } catch {
    return null;
  }
}

function normalizeEventUrl(href: string): string {
  try {
    if (href.startsWith('http')) return href;
    return new URL(href, EVENTBRITE_BASE).toString();
  } catch {
    return SINGAPORE_EVENTS_URL;
  }
}

function buildDescription(eventData: EventData): string {
  const parts: string[] = [];
  if (eventData.description) parts.push(eventData.description);
  if (eventData.dateText) parts.push(`Date: ${eventData.dateText}`);
  if (eventData.timeText) parts.push(`Time: ${eventData.timeText}`);
  if (eventData.venueText) parts.push(`Venue: ${eventData.venueText}`);
  if (eventData.priceText) parts.push(`Price: ${eventData.priceText}`);

  if (parts.length === 0) {
    return 'Imported from Eventbrite Singapore';
  }

  return parts.join('\n').slice(0, 1000);
}

export class EventbriteScraperService {
  async scrapeEvents(maxEvents = config.eventbriteMaxEvents || 100): Promise<EventbriteRecord[]> {
    const browser = await chromium.launch({ headless: config.eventbriteHeadless !== false });
    const context = await browser.newContext({
      userAgent: 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
      locale: 'en-SG',
      timezoneId: 'Asia/Singapore',
    });

    const page = await context.newPage();
    const events = new Map<string, EventData>();

    try {
      // Navigate to Singapore events page
      await page.goto(SINGAPORE_EVENTS_URL, { waitUntil: 'domcontentloaded', timeout: 60000 });
      await page.waitForTimeout(2000); // Wait for dynamic content

      // Scroll and load more events
      let previousCount = 0;
      let scrollAttempts = 0;
      const maxScrollAttempts = 10;

      while (events.size < maxEvents && scrollAttempts < maxScrollAttempts) {
        // Extract current events
        const currentEvents = await page.evaluate(() => {
          const doc = (globalThis as any).document;
          const win = (globalThis as any).window;
          const norm = (v: string | null | undefined) => (v || '').replace(/\s+/g, ' ').trim();
          const events: EventData[] = [];
          const seen = new Set<string>();

          const pushEvent = (rawUrl: string, payload: Omit<EventData, 'id' | 'url'>) => {
            if (!rawUrl) return;
            let url = '';
            try {
              url = rawUrl.startsWith('http') ? rawUrl : new URL(rawUrl, win.location.origin).toString();
            } catch {
              return;
            }
            const idMatch = url.match(/-tickets-(\d+)/);
            const eventId = idMatch?.[1];
            if (!eventId || seen.has(eventId)) return;
            seen.add(eventId);
            events.push({
              id: eventId,
              url,
              title: payload.title || `Eventbrite Event ${eventId}`,
              description: payload.description || '',
              dateText: payload.dateText || '',
              timeText: payload.timeText || '',
              venueText: payload.venueText || '',
              priceText: payload.priceText || '',
            });
          };

          const scripts = Array.from(doc.querySelectorAll('script[type="application/ld+json"]')) as any[];
          for (const script of scripts) {
            try {
              const parsed = JSON.parse(script.textContent || '{}');
              const items = Array.isArray(parsed?.itemListElement) ? parsed.itemListElement : [];
              for (const wrapped of items) {
                const item = wrapped?.item || wrapped;
                const start = item?.startDate ? new Date(item.startDate) : null;
                const dateText = start && !Number.isNaN(start.getTime()) ? start.toDateString() : '';
                const timeText = start && !Number.isNaN(start.getTime())
                  ? start.toLocaleTimeString('en-SG', { hour: '2-digit', minute: '2-digit' })
                  : '';
                const venueText = norm(
                  item?.location?.name
                  || item?.location?.address?.streetAddress
                  || item?.location?.address?.addressLocality,
                );
                const priceText = norm(
                  item?.offers?.price
                    ? `${item.offers.priceCurrency || '$'}${item.offers.price}`
                    : '',
                );

                pushEvent(String(item?.url || ''), {
                  title: norm(item?.name),
                  description: norm(item?.description),
                  dateText,
                  timeText,
                  venueText,
                  priceText,
                });
              }
            } catch {
              continue;
            }
          }

          const anchors = Array.from(doc.querySelectorAll('a[href*="-tickets-"]')) as any[];
          for (const anchor of anchors) {
            const card = anchor.closest('article,li,div');
            const title = norm(anchor.textContent) || norm(card?.querySelector('h2,h3,p')?.textContent as string | undefined);
            const dateText = norm(card?.querySelector('time,[class*="date"]')?.textContent as string | undefined);
            const timeText = norm(card?.querySelector('[class*="time"]')?.textContent as string | undefined);
            const venueText = norm(card?.querySelector('[class*="venue"],[class*="location"]')?.textContent as string | undefined);
            const priceText = norm(card?.querySelector('[class*="price"]')?.textContent as string | undefined);

            pushEvent(anchor.href || anchor.getAttribute('href') || '', {
              title,
              description: '',
              dateText,
              timeText,
              venueText,
              priceText,
            });
          }

          return events;
        });

        // Add new events to our map
        for (const event of currentEvents) {
          if (!events.has(event.id)) {
            events.set(event.id, event);
          }
        }

        // Check if we got new events
        if (events.size === previousCount) {
          scrollAttempts++;
        } else {
          scrollAttempts = 0;
          previousCount = events.size;
        }

        // Scroll down to load more events
        if (events.size < maxEvents && scrollAttempts < maxScrollAttempts) {
          await page.evaluate(() => {
            const win = (globalThis as any).window;
            const doc = (globalThis as any).document;
            win.scrollTo(0, doc.body.scrollHeight);
          });
          await page.waitForTimeout(2000);
        }
      }

      // Now visit individual event pages to get detailed descriptions
      const records: EventbriteRecord[] = [];
      let processed = 0;

      for (const [eventId, eventData] of events.entries()) {
        if (processed >= maxEvents) break;

        try {
          await page.goto(eventData.url, { waitUntil: 'domcontentloaded', timeout: 30000 });
          await page.waitForTimeout(1000);

          const detailedData = await page.evaluate(() => {
            const doc = (globalThis as any).document;
            // Extract detailed description
            const descriptionElement = doc.querySelector('[data-testid="event-description"]') ||
                                     doc.querySelector('[class*="description"]') ||
                                     doc.querySelector('[class*="summary"]');
            const description = descriptionElement?.textContent?.trim() || '';

            // Try to get more precise venue information
            const venueElement = doc.querySelector('[data-testid="venue-name"]') ||
                               doc.querySelector('[class*="venue"]') ||
                               doc.querySelector('[data-testid="event-card-venue"]');
            const venueText = venueElement?.textContent?.trim() || '';

            return {
              description,
              venueText: venueText || undefined,
            };
          });

          // Update event data with detailed information
          eventData.description = detailedData.description || eventData.description;
          if (detailedData.venueText) {
            eventData.venueText = detailedData.venueText;
          }

          records.push({
            externalId: `eventbrite:${eventId}`,
            title: eventData.title.slice(0, 255),
            description: buildDescription(eventData),
            address: (eventData.venueText || 'Singapore').slice(0, 500),
            latitude: SG_CENTER.lat,
            longitude: SG_CENTER.lng,
            externalLink: eventData.url,
            startTime: toDateTime(eventData.dateText, eventData.timeText),
            endTime: null, // Eventbrite doesn't always provide end times on cards
          });

          processed++;
          await page.waitForTimeout(500); // Be respectful to the server

        } catch (error) {
          console.warn(`Failed to scrape event ${eventId}:`, error);
          // Still add the basic event data
          records.push({
            externalId: `eventbrite:${eventId}`,
            title: eventData.title.slice(0, 255),
            description: buildDescription(eventData),
            address: (eventData.venueText || 'Singapore').slice(0, 500),
            latitude: SG_CENTER.lat,
            longitude: SG_CENTER.lng,
            externalLink: eventData.url,
            startTime: toDateTime(eventData.dateText, eventData.timeText),
            endTime: null,
          });
          processed++;
        }
      }

      return records;

    } finally {
      await context.close();
      await browser.close();
    }
  }
}

export const eventbriteScraperService = new EventbriteScraperService();