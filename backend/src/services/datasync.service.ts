/**
 * GoJio Platform - Data Sync Service
 * UC18: Retrieve Activity Data from data.gov.sg APIs
 * FR 7.x: Government open data integration
 * NFR-7: Data freshness within 24 hours
 */

import prisma from '../utils/prisma';
import { ActivityCategory, ActivityStatus, DataSourceType, SyncStatus } from '../types/prisma-enums';
import { config } from '../config';
import { culturePassScraperService } from './culturepass.scraper';
import { eventbriteScraperService } from './eventbrite.scraper';

// data.gov.sg API endpoints (public, no auth required)
const DATA_SOURCES = [
  {
    name: 'SportSG Sport Facilities',
    provider: 'SportSG',
    baseUrl: 'https://data.gov.sg/api/action/datastore_search',
    resourceId: 'a3c2c547-e869-4fdf-9459-d56c30c10c11', // Sport facilities
    category: ActivityCategory.SPORTS,
  },
  {
    name: 'National Monuments',
    provider: 'National Heritage Board',
    baseUrl: 'https://data.gov.sg/api/action/datastore_search',
    resourceId: 'bb5b6186-51f0-489e-b5b6-77dfd8cf1c47',
    category: ActivityCategory.CULTURE,
  },
  {
    name: 'Parks',
    provider: 'National Parks Board',
    baseUrl: 'https://data.gov.sg/api/action/datastore_search',
    resourceId: '5a45245e-a6e3-4b00-9c1b-5a1a0c3c1b1b',
    category: ActivityCategory.OTHER,
  },
  {
    name: 'SG Culture Pass',
    provider: 'National Arts Council',
    baseUrl: 'https://www.sgculturepass.gov.sg',
    resourceId: 'sgculturepass-scrape',
    category: ActivityCategory.CULTURE,
  },
  {
    name: 'Eventbrite Singapore Events',
    provider: 'Eventbrite',
    baseUrl: 'https://www.eventbrite.sg',
    resourceId: 'eventbrite-sg-scrape',
    category: ActivityCategory.CULTURE,
  },
];

// Singapore bounding box defaults
const SG_CENTER = { lat: 1.3521, lng: 103.8198 };

export class DataSyncService {
  constructor(private prisma: any) {}

  /**
   * UC18: Run full data sync from all government sources
   * FR 7.2.1: Daily scheduled sync
   */
  async runSync(): Promise<{ added: number; updated: number; flagged: number; errors: string[] }> {
    console.log('[DataSync] Starting daily data sync...');
    const totals = { added: 0, updated: 0, flagged: 0, errors: [] as string[] };

    for (const source of DATA_SOURCES) {
      try {
        const result = await this.syncSource(source);
        totals.added += result.added;
        totals.updated += result.updated;
        totals.flagged += result.flagged;
      } catch (err: any) {
        console.error(`[DataSync] Error syncing ${source.name}:`, err.message);
        totals.errors.push(`${source.name}: ${err.message}`);
      }
    }

    console.log(`[DataSync] Sync complete. Added: ${totals.added}, Updated: ${totals.updated}, Flagged: ${totals.flagged}`);
    return totals;
  }

  /**
   * Sync a single data source
   */
  async syncSource(source: typeof DATA_SOURCES[0]): Promise<{ added: number; updated: number; flagged: number }> {
    // Find or create DataSource record
    let dbSource = await this.prisma.dataSource.findFirst({
      where: { name: source.name },
    });
    if (!dbSource) {
      dbSource = await this.prisma.dataSource.create({
        data: {
          type: DataSourceType.GOVERNMENT_API,
          name: source.name,
          provider: source.provider,
          baseUrl: source.baseUrl,
        },
      });
    }

    // Create sync log
    const syncLog = await this.prisma.syncLog.create({
      data: { dataSourceId: dbSource.id, status: SyncStatus.STARTED },
    });

    let added = 0, updated = 0, flagged = 0;

    try {
      // Fetch data from API
      const records = await this.fetchFromApi(source);
      const externalIds = new Set(records.map((r: any) => r.externalId));

      // Flag records no longer in source
      const existingImports = await this.prisma.activityImportRecord.findMany({
        where: { dataSourceId: dbSource.id, isCurrent: true },
      });

      for (const existing of existingImports) {
        if (!externalIds.has(existing.externalItemId)) {
          await this.prisma.activityImportRecord.update({
            where: { id: existing.id },
            data: { isCurrent: false },
          });
          // FR 7.2.3: Flag outdated entries
          await this.prisma.activity.update({
            where: { id: existing.activityId },
            data: { status: ActivityStatus.CANCELLED },
          }).catch(() => {});
          flagged++;
        }
      }

      // Upsert records
      for (const record of records) {
        try {
          const importRecord = await this.prisma.activityImportRecord.findFirst({
            where: { dataSourceId: dbSource.id, externalItemId: record.externalId },
          });

          if (importRecord) {
            // Update existing
            await this.prisma.activity.update({
              where: { id: importRecord.activityId },
              data: {
                title: record.title,
                description: record.description,
                address: record.address,
                latitude: record.latitude,
                longitude: record.longitude,
                externalLink: record.externalLink,
                status: ActivityStatus.PUBLISHED,
              },
            });
            await this.prisma.activityImportRecord.update({
              where: { id: importRecord.id },
              data: { lastImportedAt: new Date(), isCurrent: true },
            });
            updated++;
          } else {
            // Find/create a system user for government data
            const systemUser = await this.getOrCreateSystemUser();

            const activity = await this.prisma.activity.create({
              data: {
                title: record.title,
                description: record.description,
                category: source.category,
                address: record.address,
                latitude: record.latitude,
                longitude: record.longitude,
                startTime: record.startTime || new Date(),
                endTime: record.endTime || new Date(Date.now() + 365 * 24 * 60 * 60 * 1000),
                externalLink: record.externalLink,
                status: ActivityStatus.PUBLISHED,
                dataSourceType: DataSourceType.GOVERNMENT_API,
                organiserId: systemUser.id,
                dataSourceId: dbSource.id,
              },
            });

            await this.prisma.activityImportRecord.create({
              data: {
                activityId: activity.id,
                dataSourceId: dbSource.id,
                externalItemId: record.externalId,
              },
            });
            added++;
          }
        } catch (err: any) {
          console.warn(`[DataSync] Skipping invalid record ${record.externalId}:`, err.message);
        }
      }

      // Update sync log
      await this.prisma.syncLog.update({
        where: { id: syncLog.id },
        data: {
          endedAt: new Date(),
          status: SyncStatus.SUCCESS,
          recordsAdded: added,
          recordsUpdated: updated,
        },
      });

      // Update DataSource lastSyncAt
      await this.prisma.dataSource.update({
        where: { id: dbSource.id },
        data: { lastSyncAt: new Date() },
      });

    } catch (err: any) {
      await this.prisma.syncLog.update({
        where: { id: syncLog.id },
        data: {
          endedAt: new Date(),
          status: SyncStatus.FAILED,
          errorSummary: err.message,
        },
      });
      throw err;
    }

    return { added, updated, flagged };
  }

  /**
   * Fetch data from data.gov.sg API
   * Returns normalised records
   */
  private async fetchFromApi(source: typeof DATA_SOURCES[0]): Promise<any[]> {
    if (source.name === 'SG Culture Pass') {
      return this.fetchFromSgCulturePass(source);
    }

    if (source.name === 'Eventbrite Singapore Events') {
      return this.fetchFromEventbrite(source);
    }

    const url = `${source.baseUrl}?resource_id=${source.resourceId}&limit=1000`;

    const response = await fetch(url, {
      headers: { 'Content-Type': 'application/json' },
      signal: AbortSignal.timeout(30000),
    });

    if (!response.ok) {
      throw new Error(`API returned ${response.status}: ${response.statusText}`);
    }

    const data = await response.json() as any;

    if (!data.success || !data.result?.records) {
      // Return empty if API returns no records (graceful handling)
      return [];
    }

    return data.result.records
      .map((r: any) => this.normaliseRecord(r, source.category))
      .filter((r: any) => r !== null);
  }

  private async fetchFromSgCulturePass(source: typeof DATA_SOURCES[0]): Promise<any[]> {
    if (config.culturePassUsePlaywright) {
      try {
        const records = await culturePassScraperService.scrapeEvents();
        if (records.length > 0) {
          return records;
        }
      } catch (err: any) {
        console.warn(`[DataSync] SG Culture Pass Playwright scrape failed, falling back to sitemap: ${err?.message || err}`);
      }
    }

    return this.fetchFromSgCulturePassSitemap(source);
  }

  private async fetchFromSgCulturePassSitemap(source: typeof DATA_SOURCES[0]): Promise<any[]> {
    const response = await fetch(`${source.baseUrl}/sitemap.xml`, {
      headers: { Accept: 'application/xml,text/xml;q=0.9,*/*;q=0.8' },
      signal: AbortSignal.timeout(30000),
    });

    if (!response.ok) {
      throw new Error(`SG Culture Pass sitemap returned ${response.status}: ${response.statusText}`);
    }

    const xml = await response.text();
    const locMatches = [...xml.matchAll(/<loc>(.*?)<\/loc>/g)].map(m => m[1]);
    const eventLinks = locMatches
      .filter((u) => u.includes('/events/'))
      .filter((u) => !u.includes('/events/undefined'));

    const uniqueBySlug = new Map<string, string>();
    for (const link of eventLinks) {
      const noQuery = link.split('?')[0];
      const slug = noQuery.split('/events/')[1];
      if (!slug) continue;
      if (!uniqueBySlug.has(slug)) uniqueBySlug.set(slug, noQuery);
    }

    const records = [...uniqueBySlug.entries()].slice(0, config.culturePassMaxEvents).map(([slug, link]) => {
      const title = this.titleFromSlug(slug);
      return {
        externalId: `sgculturepass:${slug}`,
        title,
        description: 'Imported from SG Culture Pass sitemap (metadata-limited due to source anti-bot protection).',
        address: 'Singapore',
        latitude: SG_CENTER.lat,
        longitude: SG_CENTER.lng,
        externalLink: link,
        startTime: null,
        endTime: null,
      };
    });

    return records;
  }

  private async fetchFromEventbrite(source: typeof DATA_SOURCES[0]): Promise<any[]> {
    if (config.eventbriteUsePlaywright) {
      try {
        const records = await eventbriteScraperService.scrapeEvents();
        if (records.length > 0) {
          return records;
        }
      } catch (err: any) {
        console.warn(`[DataSync] Eventbrite Playwright scrape failed, falling back to alternative: ${err?.message || err}`);
      }
    }

    return this.fetchFromEventbriteSitemap(source);
  }

  private async fetchFromEventbriteSitemap(source: typeof DATA_SOURCES[0]): Promise<any[]> {
    // Eventbrite doesn't have a traditional sitemap, so we'll try to get basic event listings
    // from their Singapore events page
    try {
      const response = await fetch(`${source.baseUrl}/d/singapore--singapore/events/`, {
        headers: {
          'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        },
        signal: AbortSignal.timeout(30000),
      });

      if (!response.ok) {
        throw new Error(`Eventbrite returned ${response.status}: ${response.statusText}`);
      }

      const html = await response.text();

      // Extract event URLs from the HTML (basic regex approach as fallback)
      const eventUrlRegex = /href="([^"]*\/e\/[^"]*-tickets-\d+[^"]*)"/g;
      const matches = [...html.matchAll(eventUrlRegex)].map(m => m[1]);

      const uniqueUrls = [...new Set(matches
        .filter(url => url.includes('/e/'))
        .slice(0, config.eventbriteMaxEvents || 50)
      )];

      const records = uniqueUrls.map((url, index) => {
        const fullUrl = url.startsWith('http') ? url : `${source.baseUrl}${url}`;
        const title = this.extractTitleFromUrl(url) || `Eventbrite Event ${index + 1}`;

        return {
          externalId: `eventbrite:fallback:${index}`,
          title,
          description: 'Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).',
          address: 'Singapore',
          latitude: SG_CENTER.lat,
          longitude: SG_CENTER.lng,
          externalLink: fullUrl,
          startTime: null,
          endTime: null,
        };
      });

      return records;
    } catch (err: any) {
      console.warn(`[DataSync] Eventbrite fallback scraping failed: ${err.message}`);
      return [];
    }
  }

  private extractTitleFromUrl(url: string): string {
    try {
      // Extract title from Eventbrite URL format: /e/event-name-tickets-123456789
      const match = url.match(/\/e\/([^-]+(?:-[^-]+)*)-tickets/);
      if (match) {
        const slug = match[1];
        const cleaned = slug
          .replace(/-/g, ' ')
          .replace(/\s+/g, ' ')
          .trim();
        const titled = cleaned.replace(/\b\w/g, (c) => c.toUpperCase());
        return titled.length > 0 ? titled.slice(0, 255) : 'Eventbrite Event';
      }
    } catch {
      // Ignore errors
    }
    return 'Eventbrite Event';
  }

  private titleFromSlug(slug: string): string {
    const cleaned = slug
      .replace(/[_-]+/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
    const titled = cleaned.replace(/\b\w/g, (c) => c.toUpperCase());
    return titled.length > 0 ? titled.slice(0, 255) : 'SG Culture Pass Event';
  }

  /**
   * Normalise a government API record into our format
   */
  private normaliseRecord(record: any, category: ActivityCategory): any {
    try {
      // Different datasets have different field names - handle common patterns
      const title =
        record.name || record.facility_name || record.monument_name || record.park_name ||
        record.description || record.Name || 'Unknown Location';

      const description =
        record.description || record.facility_type || record.type || `${category} location in Singapore`;

      const address =
        record.address || record.location_name || record.address_full ||
        record.postal_code ? `Singapore ${record.postal_code}` : 'Singapore';

      const lat = parseFloat(record.latitude || record.lat || SG_CENTER.lat);
      const lng = parseFloat(record.longitude || record.lng || record.lon || SG_CENTER.lng);

      if (isNaN(lat) || isNaN(lng)) return null;
      // Filter out records clearly outside Singapore
      if (lat < 1.1 || lat > 1.5 || lng < 103.5 || lng > 104.1) return null;

      return {
        externalId: String(record._id || record.id || `${title}-${lat}-${lng}`),
        title: String(title).slice(0, 255),
        description: String(description).slice(0, 1000),
        address: String(address).slice(0, 500),
        latitude: lat,
        longitude: lng,
        externalLink: record.url || record.website || null,
        startTime: null,
        endTime: null,
      };
    } catch {
      return null;
    }
  }

  /**
   * Get sync status/logs
   */
  async getSyncLogs(limit = 20): Promise<any[]> {
    return this.prisma.syncLog.findMany({
      orderBy: { startedAt: 'desc' },
      take: limit,
      include: { dataSource: { select: { name: true, provider: true } } },
    });
  }

  /**
   * Get or create a system user for government-imported activities
   */
  private async getOrCreateSystemUser(): Promise<any> {
    const systemEmail = 'system@gojio.sg';
    let user = await this.prisma.user.findUnique({ where: { email: systemEmail } });
    if (!user) {
      const bcrypt = await import('bcrypt');
      user = await this.prisma.user.create({
        data: {
          email: systemEmail,
          name: 'GoJio System',
          pwHash: await bcrypt.hash('system-not-for-login-' + Date.now(), 10),
          role: 'ADMIN',
          planningArea: 'Singapore',
          isVerified: true,
        },
      });
    }
    return user;
  }
}

export const dataSyncService = new DataSyncService(prisma);

/**
 * Schedule daily sync job (FR 7.2.1)
 * Call this from the server startup
 */
export function scheduleDailySync(): void {
  const TWENTY_FOUR_HOURS = 24 * 60 * 60 * 1000;

  const runSync = async () => {
    console.log('[DataSync] Running scheduled daily sync...');
    try {
      await dataSyncService.runSync();
    } catch (err) {
      console.error('[DataSync] Scheduled sync failed:', err);
    }
  };

  // Run once on startup, then every 24 hours
  setTimeout(runSync, 5000); // delay 5s after startup
  setInterval(runSync, TWENTY_FOUR_HOURS);
  console.log('[DataSync] Daily sync scheduler initialised');
}
