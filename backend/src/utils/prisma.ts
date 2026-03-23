/**
 * GoJio Platform - Prisma Client Instance
 * Singleton pattern for database connection
 * 
 * NOTE: Run `npx prisma generate` before first use to generate the client.
 */

// eslint-disable-next-line @typescript-eslint/no-var-requires
const { PrismaClient } = require('@prisma/client');

declare global {
  // eslint-disable-next-line no-var
  var prisma: any;
}

export const prisma =
  global.prisma ||
  new PrismaClient({
    log: process.env.NODE_ENV === 'development' ? ['query', 'error', 'warn'] : ['error'],
  });

if (process.env.NODE_ENV !== 'production') {
  global.prisma = prisma;
}

export default prisma;
