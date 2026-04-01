import { culturePassScraperService } from '../services/culturepass.scraper';

async function main() {
  const records = await culturePassScraperService.scrapeEvents();
  console.log(`[CulturePass] scraped ${records.length} event records`);
  for (const record of records.slice(0, 10)) {
    console.log(`- ${record.externalId} | ${record.title} | ${record.address}`);
  }
}

main().catch((err) => {
  console.error('[CulturePass] scrape failed:', err);
  process.exit(1);
});
