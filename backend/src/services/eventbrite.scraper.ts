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

        // Treat scraped hours/minutes as SGT (UTC+8) and store as proper UTC
        const SGT_OFFSET = 8 * 60 * 60 * 1000;
        date.setTime(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate(), hours, minutes, 0, 0) - SGT_OFFSET);
      }
    }

    return date;
  } catch {
    return null;
  }
}


function buildDescription(description: string): string {
  return description.trim().slice(0, 1000) || 'Imported from Eventbrite Singapore';
}

async function geocodeAddress(address: string): Promise<{ lat: number; lng: number } | null> {
  if (!address) return null;
  // Singapore postal codes (6 digits) are unique and most reliable for geocoding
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
    return { lat, lng };
  } catch {
    return null;
  }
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

            // Extract from JSON-LD (most reliable source)
            let ldAddress = '';
            let ldLat = 0;
            let ldLng = 0;
            let ldStartTime = '';
            let ldEndTime = '';
            let ldDescription = '';

            const scripts = Array.from(doc.querySelectorAll('script[type="application/ld+json"]')) as any[];
            for (const script of scripts) {
              try {
                const data = JSON.parse((script as any).textContent || '{}');
                const item = Array.isArray(data) ? data[0] : data;
                if (item?.['@type'] === 'Event' || item?.startDate) {
                  ldDescription = (item.description || '').replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();
                  ldStartTime = item.startDate || '';
                  ldEndTime = item.endDate || '';
                  ldLat = item.location?.geo?.latitude ? parseFloat(item.location.geo.latitude) : 0;
                  ldLng = item.location?.geo?.longitude ? parseFloat(item.location.geo.longitude) : 0;
                  const street = item.location?.address?.streetAddress || '';
                  const locality = item.location?.address?.addressLocality || '';
                  ldAddress = [street, locality].filter(Boolean).join(', ');
                  break;
                }
              } catch { continue; }
            }

            // Fallback: DOM description
            if (!ldDescription) {
              const el = doc.querySelector('[data-testid="event-description"]') ||
                         doc.querySelector('[class*="description"]');
              ldDescription = (el as any)?.textContent?.trim() || '';
            }

            return { description: ldDescription, address: ldAddress, lat: ldLat, lng: ldLng, startTime: ldStartTime, endTime: ldEndTime };
          });

          let lat = detailedData.lat || 0;
          let lng = detailedData.lng || 0;

          // Geocode via OneMap if JSON-LD had no coordinates but we have an address
          if ((!lat || !lng) && detailedData.address) {
            const geo = await geocodeAddress(detailedData.address);
            if (geo) { lat = geo.lat; lng = geo.lng; }
          }

          // If no coordinates found, mark as online event
          const isOnline = !lat || !lng;
          if (isOnline) { lat = SG_CENTER.lat; lng = SG_CENTER.lng; }

          const address = isOnline ? 'Online' : (detailedData.address || eventData.venueText || 'Singapore');
          const startTime = detailedData.startTime ? new Date(detailedData.startTime) : toDateTime(eventData.dateText, eventData.timeText);
          const endTime = detailedData.endTime ? new Date(detailedData.endTime) : null;

          records.push({
            externalId: `eventbrite:${eventId}`,
            title: eventData.title.slice(0, 255),
            description: buildDescription(detailedData.description || eventData.description),
            address: address.slice(0, 500),
            latitude: lat,
            longitude: lng,
            externalLink: eventData.url,
            startTime,
            endTime,
          });

          processed++;
          await page.waitForTimeout(500); // Be respectful to the server

        } catch (error) {
          console.warn(`Failed to scrape event ${eventId}:`, error);
          // Still add the basic event data
          records.push({
            externalId: `eventbrite:${eventId}`,
            title: eventData.title.slice(0, 255),
            description: buildDescription(eventData.description),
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