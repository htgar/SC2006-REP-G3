import { dataSyncService } from '../services/datasync.service';
import { ActivityCategory } from '../types/prisma-enums';

const source = {
  name: 'SG Culture Pass',
  provider: 'National Arts Council',
  baseUrl: 'https://www.sgculturepass.gov.sg',
  resourceId: 'sgculturepass-scrape',
  category: ActivityCategory.CULTURE,
};

async function main() {
  console.log('[Sync] Starting SG Culture Pass sync...');
  const result = await dataSyncService.syncSource(source);
  console.log(`[Sync] Done — added: ${result.added}, updated: ${result.updated}, flagged: ${result.flagged}`);
  process.exit(0);
}

main().catch(err => {
  console.error('[Sync] Failed:', err);
  process.exit(1);
});
