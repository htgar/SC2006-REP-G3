import prisma from '../utils/prisma';
import { assignPlanningArea } from '../utils/planningArea';
import { DataSourceType } from '../types/prisma-enums';

async function main() {
  const activities = await prisma.activity.findMany({
    where: { dataSourceType: { not: DataSourceType.USER_GENERATED }, planningArea: null },
    select: { id: true, latitude: true, longitude: true },
  });
  console.log(`Backfilling ${activities.length} scraped activities...`);
  for (const a of activities) {
    await prisma.activity.update({
      where: { id: a.id },
      data: { planningArea: assignPlanningArea(a.latitude, a.longitude) },
    });
  }
  console.log('Done.');
  await prisma.$disconnect();
}

main().catch(err => { console.error(err); process.exit(1); });
