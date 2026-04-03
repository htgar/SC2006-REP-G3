import { eventbriteScraperService } from '../services/eventbrite.scraper';

async function main() {
  const records = await eventbriteScraperService.scrapeEvents();
  console.log(`[Eventbrite] scraped ${records.length} event records`);
  for (const record of records.slice(0, 10)) {
    console.log(`- ${record.externalId} | ${record.title} | ${record.address}`);
  }
}

main().catch((err) => {
  console.error('[Eventbrite] scrape failed:', err);
  process.exit(1);
});
