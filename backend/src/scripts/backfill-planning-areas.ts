import prisma from '../utils/prisma';
import { assignPlanningArea } from '../utils/planningArea';
import { DataSourceType } from '../types/prisma-enums';

async function main() {
  // Scraped events: assign by coordinates
  const scraped = await prisma.activity.findMany({
    where: { dataSourceType: { not: DataSourceType.USER_GENERATED }, planningArea: null },
    select: { id: true, latitude: true, longitude: true },
  });
  console.log(`Backfilling ${scraped.length} scraped activities...`);
  for (const a of scraped) {
    await prisma.activity.update({
      where: { id: a.id },
      data: { planningArea: assignPlanningArea(a.latitude, a.longitude) },
    });
  }

  // User-created events: assign from organiser's planning area
  const userCreated = await prisma.activity.findMany({
    where: { dataSourceType: DataSourceType.USER_GENERATED, planningArea: null },
    include: { organiser: { select: { planningArea: true } } },
  });
  console.log(`Backfilling ${userCreated.length} user-created activities...`);
  for (const a of userCreated) {
    if (a.organiser?.planningArea) {
      await prisma.activity.update({
        where: { id: a.id },
        data: { planningArea: a.organiser.planningArea },
      });
    }
  }

  console.log('Done.');
  await prisma.$disconnect();
}

main().catch(err => { console.error(err); process.exit(1); });
