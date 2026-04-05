import { dataSyncService } from '../services/datasync.service';
import { ActivityCategory } from '../types/prisma-enums';

const source = {
  name: 'Eventbrite Singapore Events',
  provider: 'Eventbrite',
  baseUrl: 'https://www.eventbrite.sg',
  resourceId: 'eventbrite-sg-scrape',
  category: ActivityCategory.CULTURE,
};

async function main() {
  console.log('[Sync] Starting Eventbrite sync...');
  const result = await dataSyncService.syncSource(source);
  console.log(`[Sync] Done — added: ${result.added}, updated: ${result.updated}, flagged: ${result.flagged}`);
  process.exit(0);
}

main().catch(err => {
  console.error('[Sync] Failed:', err);
  process.exit(1);
});
