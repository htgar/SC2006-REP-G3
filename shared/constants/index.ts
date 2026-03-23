/**
 * GoJio Platform - Shared Constants
 * Configuration values used across frontend and backend
 */

// TODO: Move sensitive values to environment variables
// TODO: Review and finalize values with team

// =====================================================================
// SINGAPORE PLANNING AREAS (NFR-21)
// =====================================================================

export const PLANNING_AREAS = [
  'Ang Mo Kio',
  'Bedok',
  'Bishan',
  'Boon Lay',
  'Bukit Batok',
  'Bukit Merah',
  'Bukit Panjang',
  'Bukit Timah',
  'Central Water Catchment',
  'Changi',
  'Changi Bay',
  'Choa Chu Kang',
  'Clementi',
  'Downtown Core',
  'Geylang',
  'Hougang',
  'Jurong East',
  'Jurong West',
  'Kallang',
  'Lim Chu Kang',
  'Mandai',
  'Marine Parade',
  'Marina East',
  'Marina South',
  'Museum',
  'Newton',
  'North-Eastern Islands',
  'Novena',
  'Orchard',
  'Outram',
  'Pasir Ris',
  'Paya Lebar',
  'Pioneer',
  'Punggol',
  'Queenstown',
  'River Valley',
  'Rochor',
  'Seletar',
  'Sembawang',
  'Sengkang',
  'Serangoon',
  'Simpang',
  'Singapore River',
  'Southern Islands',
  'Straits View',
  'Sungei Kadut',
  'Tampines',
  'Tanglin',
  'Tengah',
  'Toa Payoh',
  'Tuas',
  'Western Islands',
  'Western Water Catchment',
  'Woodlands',
  'Yishun',
] as const;

export type PlanningArea = (typeof PLANNING_AREAS)[number];

// =====================================================================
// DISTANCE RADIUS OPTIONS (FR 2.2.3)
// =====================================================================

export const DISTANCE_RADIUS_OPTIONS = [
  { label: '1 km', value: 1 },
  { label: '2 km', value: 2 },
  { label: '5 km', value: 5 },
  { label: 'Citywide', value: null },
] as const;

// =====================================================================
// VALIDATION CONSTANTS
// =====================================================================

export const VALIDATION = {
  PASSWORD_MIN_LENGTH: 8,
  PASSWORD_PATTERN: /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/,
  EMAIL_PATTERN: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
  MAX_IMAGE_SIZE_BYTES: 5 * 1024 * 1024, // 5MB (FR 6.1.4)
  ALLOWED_IMAGE_TYPES: ['image/jpeg', 'image/png', 'image/webp'],
  MAX_MESSAGE_LENGTH: 2000,
  MAX_ACTIVITY_TITLE_LENGTH: 100,
  MAX_ACTIVITY_DESCRIPTION_LENGTH: 5000,
} as const;

// =====================================================================
// TIMING CONSTANTS (from NFRs)
// =====================================================================

export const TIMING = {
  SESSION_TIMEOUT_MINUTES: 30,
  MESSAGE_DELIVERY_TIMEOUT_MS: 2000, // NFR-6
  NOTIFICATION_DELIVERY_TIMEOUT_MS: 30000, // FR 4.3.3
  CONNECTION_REQUEST_EXPIRY_DAYS: 7,
  DATA_SYNC_INTERVAL_HOURS: 24, // NFR-7
} as const;

// =====================================================================
// MAP CONFIGURATION (NFR-22)
// =====================================================================

export const MAP_CONFIG = {
  DEFAULT_CENTER: {
    latitude: 1.3521,
    longitude: 103.8198,
  },
  DEFAULT_ZOOM: 12,
  MIN_ZOOM: 10,
  MAX_ZOOM: 18,
  CLUSTER_RADIUS: 50,
} as const;

// =====================================================================
// PAGINATION DEFAULTS
// =====================================================================

export const PAGINATION = {
  DEFAULT_PAGE: 1,
  DEFAULT_LIMIT: 20,
  MAX_LIMIT: 100,
} as const;
