import { visitSingaporeScraperService } from '../services/visitsingapore.scraper';

async function main() {
  const records = await visitSingaporeScraperService.scrapeEvents();
  console.log(`[VisitSingapore] scraped ${records.length} event records`);
  for (const record of records.slice(0, 10)) {
    console.log(`- ${record.externalId} | ${record.title} | ${record.address}`);
  }
}

main().catch((err) => {
  console.error('[VisitSingapore] scrape failed:', err);
  process.exit(1);
});
