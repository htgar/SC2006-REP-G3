/**
 * GoJio Platform - Database Seed
 * Seeds development data for testing
 */
import { PrismaClient, UserRole, ActivityCategory, ActivityStatus, DataSourceType } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

const SG_PLANNING_AREAS = [
  'Ang Mo Kio', 'Bedok', 'Bishan', 'Bukit Batok', 'Bukit Merah',
  'Bukit Panjang', 'Bukit Timah', 'Central Area', 'Choa Chu Kang',
  'Clementi', 'Geylang', 'Hougang', 'Jurong East', 'Jurong West',
  'Kallang', 'Marine Parade', 'Novena', 'Pasir Ris', 'Punggol',
  'Queenstown', 'Sembawang', 'Sengkang', 'Serangoon', 'Tampines',
  'Toa Payoh', 'Woodlands', 'Yishun',
];

async function main() {
  console.log('🌱 Seeding database...');

  // Create admin/organiser users
  const pwHash = await bcrypt.hash('Password1', 10);

  const organiser1 = await prisma.user.upsert({
    where: { email: 'organiser@gojio.sg' },
    update: {},
    create: {
      email: 'organiser@gojio.sg',
      name: 'Community Organiser',
      pwHash,
      role: UserRole.ORGANISER,
      planningArea: 'Toa Payoh',
      interestPreferences: [ActivityCategory.SPORTS, ActivityCategory.CULTURE],
      locationSharingEnabled: true,
      isVerified: true,
    },
  });

  const participant1 = await prisma.user.upsert({
    where: { email: 'alice@example.com' },
    update: {},
    create: {
      email: 'alice@example.com',
      name: 'Alice Tan',
      pwHash,
      role: UserRole.PARTICIPANT,
      planningArea: 'Toa Payoh',
      interestPreferences: [ActivityCategory.SPORTS, ActivityCategory.WELLNESS],
      locationSharingEnabled: true,
      latitude: 1.3343,
      longitude: 103.8470,
    },
  });

  const participant2 = await prisma.user.upsert({
    where: { email: 'bob@example.com' },
    update: {},
    create: {
      email: 'bob@example.com',
      name: 'Bob Lim',
      pwHash,
      role: UserRole.PARTICIPANT,
      planningArea: 'Bishan',
      interestPreferences: [ActivityCategory.CULTURE, ActivityCategory.ARTS],
      locationSharingEnabled: true,
      latitude: 1.3526,
      longitude: 103.8352,
    },
  });

  const participant3 = await prisma.user.upsert({
    where: { email: 'carol@example.com' },
    update: {},
    create: {
      email: 'carol@example.com',
      name: 'Carol Wong',
      pwHash,
      role: UserRole.PARTICIPANT,
      planningArea: 'Hougang',
      interestPreferences: [ActivityCategory.SPORTS, ActivityCategory.FAMILY],
      locationSharingEnabled: true,
      latitude: 1.3612,
      longitude: 103.8863,
    },
  });

  console.log('✅ Users created');

  // Create sample activities
  const activities = [
    {
      title: 'Badminton Meetup @ Toa Payoh Sports Hall',
      description: 'Join us for a friendly badminton session every Saturday morning. All skill levels welcome! Bring your own racket.',
      category: ActivityCategory.SPORTS,
      address: 'Toa Payoh Sports Hall, 297 Lorong 6 Toa Payoh, Singapore 319390',
      latitude: 1.3343,
      longitude: 103.8470,
      startTime: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000 + 3 * 60 * 60 * 1000),
      externalLink: 'https://www.sportshub.com.sg',
    },
    {
      title: 'Traditional Dance Workshop @ Bugis Community Centre',
      description: 'Learn traditional Malay and Chinese dances from experienced instructors. A great way to appreciate Singapore\'s cultural heritage.',
      category: ActivityCategory.CULTURE,
      address: 'Bugis Community Centre, 181 Rochor Rd, Singapore 188429',
      latitude: 1.3006,
      longitude: 103.8550,
      startTime: new Date(Date.now() + 4 * 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 4 * 24 * 60 * 60 * 1000 + 2 * 60 * 60 * 1000),
      externalLink: 'https://www.pa.gov.sg',
    },
    {
      title: 'Yoga in the Park @ Bishan-Ang Mo Kio Park',
      description: 'Free yoga sessions every Sunday morning at beautiful Bishan Park. Suitable for beginners. Bring a mat!',
      category: ActivityCategory.WELLNESS,
      address: 'Bishan-Ang Mo Kio Park, Singapore 579759',
      latitude: 1.3587,
      longitude: 103.8349,
      startTime: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000 + 90 * 60 * 1000),
    },
    {
      title: 'Pottery Class @ HWCC',
      description: 'Learn the basics of pottery with your community. All materials provided. Limited to 12 participants per session.',
      category: ActivityCategory.ARTS,
      address: 'Hougang Community Club, 35 Hougang Ave 3, Singapore 538840',
      latitude: 1.3622,
      longitude: 103.8863,
      startTime: new Date(Date.now() + 5 * 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 5 * 24 * 60 * 60 * 1000 + 2 * 60 * 60 * 1000),
      externalLink: 'https://www.pa.gov.sg',
    },
    {
      title: 'Cycling Tour — East Coast Park',
      description: 'Join a group cycling tour along East Coast Park. 15km route with rest stops. Bikes available for rent at the park.',
      category: ActivityCategory.SPORTS,
      address: 'East Coast Park, East Coast Parkway, Singapore 449876',
      latitude: 1.3000,
      longitude: 103.9180,
      startTime: new Date(Date.now() + 10 * 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 10 * 24 * 60 * 60 * 1000 + 3 * 60 * 60 * 1000),
    },
    {
      title: 'Japanese Cemetery Park Heritage Walk',
      description: 'Guided heritage trail through Japanese Cemetery Park — one of Singapore\'s most unique historic sites.',
      category: ActivityCategory.CULTURE,
      address: '825 Chuan Hoe Ave, Singapore 549853',
      latitude: 1.3767,
      longitude: 103.8726,
      startTime: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000 + 2 * 60 * 60 * 1000),
      externalLink: 'https://www.nhb.gov.sg',
    },
  ];

  const createdActivities = [];
  for (const a of activities) {
    const activity = await prisma.activity.upsert({
      where: { id: (createdActivities.length + 1) },
      update: {},
      create: {
        ...a,
        status: ActivityStatus.PUBLISHED,
        dataSourceType: DataSourceType.USER_GENERATED,
        organiserId: organiser1.id,
      },
    }).catch(async () => {
      return prisma.activity.create({
        data: {
          ...a,
          status: ActivityStatus.PUBLISHED,
          dataSourceType: DataSourceType.USER_GENERATED,
          organiserId: organiser1.id,
        },
      });
    });
    createdActivities.push(activity);
  }
  console.log(`✅ ${createdActivities.length} activities created`);

  // Express interests
  if (createdActivities.length >= 2) {
    await prisma.interest.upsert({
      where: { participantId_activityId: { participantId: participant1.id, activityId: createdActivities[0].id } },
      update: {},
      create: { participantId: participant1.id, activityId: createdActivities[0].id },
    });
    await prisma.interest.upsert({
      where: { participantId_activityId: { participantId: participant2.id, activityId: createdActivities[0].id } },
      update: {},
      create: { participantId: participant2.id, activityId: createdActivities[0].id },
    });
    await prisma.interest.upsert({
      where: { participantId_activityId: { participantId: participant1.id, activityId: createdActivities[1].id } },
      update: {},
      create: { participantId: participant1.id, activityId: createdActivities[1].id },
    });
    await prisma.interest.upsert({
      where: { participantId_activityId: { participantId: participant3.id, activityId: createdActivities[2].id } },
      update: {},
      create: { participantId: participant3.id, activityId: createdActivities[2].id },
    });
  }
  console.log('✅ Interests created');

  console.log('\n🎉 Seed complete!');
  console.log('Test accounts (password: Password1):');
  console.log('  organiser@gojio.sg   — Organiser');
  console.log('  alice@example.com    — Participant (Toa Payoh)');
  console.log('  bob@example.com      — Participant (Bishan)');
  console.log('  carol@example.com    — Participant (Hougang)');
}

main()
  .catch((err) => { console.error('Seed failed:', err); process.exit(1); })
  .finally(async () => prisma.$disconnect());
