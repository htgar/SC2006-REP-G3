/**
 * GoJio Platform - Data Sync Service
 * UC18: Retrieve Activity Data from data.gov.sg APIs
 * FR 7.x: Government open data integration
 * NFR-7: Data freshness within 24 hours
 */

import prisma from '../utils/prisma';
import { ActivityCategory, ActivityStatus, DataSourceType, SyncStatus } from '../types/prisma-enums';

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
];

// Singapore bounding box defaults
const SG_CENTER = { lat: 1.3521, lng: 103.8198 };
const SG_CULTURE_PASS_BASE = 'https://api.sgculturepass.gov.sg';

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
    const csrfToken = await this.getSgCulturePassCsrfToken();
    const response = await fetch(`${SG_CULTURE_PASS_BASE}/v1/public/events?page=1&pageSize=200`, {
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        Origin: source.baseUrl,
        Referer: `${source.baseUrl}/events`,
        ...(csrfToken ? { 'x-csrf-token': csrfToken } : {}),
      },
      signal: AbortSignal.timeout(30000),
    });

    if (!response.ok) {
      throw new Error(
        `SG Culture Pass API returned ${response.status}. Public endpoint may be bot-protected; sync skipped safely.`
      );
    }

    const payload = await response.json() as any;
    const items: any[] = payload?.data?.items || payload?.items || payload?.data || [];

    return items
      .map((item: any) => this.normaliseSgCulturePassRecord(item))
      .filter((r: any) => r !== null);
  }

  private async getSgCulturePassCsrfToken(): Promise<string | null> {
    const response = await fetch(`${SG_CULTURE_PASS_BASE}/api/cfg`, {
      headers: { Accept: 'application/json' },
      signal: AbortSignal.timeout(15000),
    });
    const raw = (response.headers as any).getSetCookie?.() as string[] | undefined;
    const cookieJar = raw && raw.length > 0 ? raw.join('; ') : (response.headers.get('set-cookie') || '');
    const match = cookieJar.match(/(?:^|\s|;)\s*csrf=([^;]+)/i);
    return match ? decodeURIComponent(match[1]) : null;
  }

  private normaliseSgCulturePassRecord(record: any): any {
    try {
      const venue = record?.venue || record?.location || {};
      const latRaw = venue?.latitude ?? record?.latitude ?? SG_CENTER.lat;
      const lngRaw = venue?.longitude ?? record?.longitude ?? SG_CENTER.lng;
      const lat = parseFloat(String(latRaw));
      const lng = parseFloat(String(lngRaw));
      if (isNaN(lat) || isNaN(lng)) return null;
      if (lat < 1.1 || lat > 1.5 || lng < 103.5 || lng > 104.1) return null;

      const title = record?.title || record?.name;
      if (!title) return null;

      const addressParts = [
        venue?.name,
        venue?.address,
        venue?.postalCode ? `Singapore ${venue.postalCode}` : null,
      ].filter(Boolean);

      const startTime = record?.startDate || record?.startDateTime || null;
      const endTime = record?.endDate || record?.endDateTime || null;
      const externalLink = record?.webUrl || record?.eventUrl || record?.url || record?.ticketingUrl || null;
      const externalId = record?.id || record?.eventId || record?.slug || `${title}-${startTime || ''}-${lat}-${lng}`;

      return {
        externalId: String(externalId),
        title: String(title).slice(0, 255),
        description: String(record?.description || record?.summary || 'Culture event from SG Culture Pass').slice(0, 1000),
        address: String(addressParts.join(', ') || 'Singapore').slice(0, 500),
        latitude: lat,
        longitude: lng,
        externalLink,
        startTime: startTime ? new Date(startTime) : null,
        endTime: endTime ? new Date(endTime) : null,
      };
    } catch {
      return null;
    }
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
