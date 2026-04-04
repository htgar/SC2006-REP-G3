import { esplanadeScraperService } from '../services/esplanade.scraper';

async function main() {
  const records = await esplanadeScraperService.scrapeEvents();
  console.log(`[Esplanade] scraped ${records.length} event records`);
  for (const record of records.slice(0, 10)) {
    console.log(`- ${record.externalId} | ${record.title} | ${record.address}`);
  }
}

main().catch((err) => {
  console.error('[Esplanade] scrape failed:', err);
  process.exit(1);
});
