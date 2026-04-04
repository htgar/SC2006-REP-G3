import { kallangScraperService } from '../services/kallang.scraper';

async function main() {
  const records = await kallangScraperService.scrapeEvents();
  console.log(`[Kallang] scraped ${records.length} event records`);
  for (const record of records.slice(0, 10)) {
    console.log(`- ${record.externalId} | ${record.title} | ${record.address}`);
  }
}

main().catch((err) => {
  console.error('[Kallang] scrape failed:', err);
  process.exit(1);
});
