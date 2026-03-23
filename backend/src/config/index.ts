/**
 * GoJio Platform - Backend Configuration
 * Loads and validates environment variables
 */

import dotenv from 'dotenv';

dotenv.config();

// TODO: Add validation using zod or similar
// TODO: Add different configs for dev/staging/production

export const config = {
  // Server
  port: parseInt(process.env.PORT || '3001', 10),
  nodeEnv: process.env.NODE_ENV || 'development',

  // Database
  databaseUrl: process.env.DATABASE_URL || '',

  // JWT
  jwtSecret: process.env.JWT_SECRET || 'default-secret-change-me',
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '30m',

  // CORS
  frontendUrl: process.env.FRONTEND_URL || 'http://localhost:3000',

  // File uploads
  uploadDir: process.env.UPLOAD_DIR || './uploads',
  maxFileSize: parseInt(process.env.MAX_FILE_SIZE || '5242880', 10),

  // Redis (optional)
  redisUrl: process.env.REDIS_URL,

  // TODO: Add data.gov.sg API configuration
  // dataGovSgApiKey: process.env.DATA_GOV_SG_API_KEY,
};

// Validate required config
if (!config.databaseUrl) {
  console.error('DATABASE_URL is required');
  process.exit(1);
}

if (config.nodeEnv === 'production' && config.jwtSecret === 'default-secret-change-me') {
  console.error('JWT_SECRET must be set in production');
  process.exit(1);
}
