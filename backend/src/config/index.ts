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

  // Resend (email OTP)
  resendApiKey: process.env.RESEND_API_KEY,
  resendFromEmail: process.env.RESEND_FROM_EMAIL || 'no-reply@gojio.sg',
  resendFromName: process.env.RESEND_FROM_NAME || 'GoJio',
  resendTimeoutMs: parseInt(process.env.RESEND_TIMEOUT_MS || '8000', 10),
  resendMaxRetries: parseInt(process.env.RESEND_MAX_RETRIES || '2', 10),

  // Auth OTP rate limiting
  otpIpWindowSeconds: parseInt(process.env.OTP_IP_WINDOW_SECONDS || '300', 10),
  otpIpMaxLoginAttempts: parseInt(process.env.OTP_IP_MAX_LOGIN_ATTEMPTS || '10', 10),
  otpIpMaxVerifyAttempts: parseInt(process.env.OTP_IP_MAX_VERIFY_ATTEMPTS || '20', 10),
  otpIpMaxResendAttempts: parseInt(process.env.OTP_IP_MAX_RESEND_ATTEMPTS || '8', 10),

  // Eventbrite scraping
  eventbriteUsePlaywright: (process.env.EVENTBRITE_USE_PLAYWRIGHT || 'true').toLowerCase() === 'true',
  eventbriteMaxEvents: parseInt(process.env.EVENTBRITE_MAX_EVENTS || '300', 10),
  eventbriteHeadless: (process.env.EVENTBRITE_HEADLESS || 'true').toLowerCase() === 'true',

  // SG Culture Pass scraping
  culturePassUsePlaywright: (process.env.CULTUREPASS_USE_PLAYWRIGHT || 'true').toLowerCase() === 'true',
  culturePassMaxEvents: parseInt(process.env.CULTUREPASS_MAX_EVENTS || '300', 10),
  culturePassHeadless: (process.env.CULTUREPASS_HEADLESS || 'true').toLowerCase() === 'true',

  // VisitSingapore scraping
  visitSingaporeMaxEvents: parseInt(process.env.VISITSINGAPORE_MAX_EVENTS || '200', 10),

  // The Kallang scraping
  kallangMaxEvents: parseInt(process.env.KALLANG_MAX_EVENTS || '120', 10),

  // Esplanade scraping
  esplanadeMaxEvents: parseInt(process.env.ESPLANADE_MAX_EVENTS || '120', 10),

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
