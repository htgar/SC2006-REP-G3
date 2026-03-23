/**
 * Local enum mirrors of Prisma-generated enums.
 * These are replaced by the generated @prisma/client types after running:
 *   npx prisma generate
 *
 * Values MUST match schema.prisma exactly.
 */

export const UserRole = {
  PARTICIPANT: 'PARTICIPANT',
  ORGANISER: 'ORGANISER',
  ADMIN: 'ADMIN',
} as const;
export type UserRole = (typeof UserRole)[keyof typeof UserRole];

export const ActivityCategory = {
  SPORTS: 'SPORTS',
  ARTS: 'ARTS',
  CULTURE: 'CULTURE',
  FOOD: 'FOOD',
  WELLNESS: 'WELLNESS',
  EDUCATION: 'EDUCATION',
  VOLUNTEERING: 'VOLUNTEERING',
  FAMILY: 'FAMILY',
  OTHER: 'OTHER',
} as const;
export type ActivityCategory = (typeof ActivityCategory)[keyof typeof ActivityCategory];

export const ActivityStatus = {
  DRAFT: 'DRAFT',
  PUBLISHED: 'PUBLISHED',
  CANCELLED: 'CANCELLED',
  COMPLETED: 'COMPLETED',
} as const;
export type ActivityStatus = (typeof ActivityStatus)[keyof typeof ActivityStatus];

export const RequestStatus = {
  PENDING: 'PENDING',
  ACCEPTED: 'ACCEPTED',
  DECLINED: 'DECLINED',
  CANCELLED: 'CANCELLED',
  EXPIRED: 'EXPIRED',
} as const;
export type RequestStatus = (typeof RequestStatus)[keyof typeof RequestStatus];

export const NotificationType = {
  MESSAGE: 'MESSAGE',
  CONNECTION_REQUEST: 'CONNECTION_REQUEST',
  REQUEST_ACCEPTED: 'REQUEST_ACCEPTED',
  REQUEST_DECLINED: 'REQUEST_DECLINED',
  INTEREST_MATCH: 'INTEREST_MATCH',
  ACTIVITY_UPDATE: 'ACTIVITY_UPDATE',
  ACTIVITY_CANCELLED: 'ACTIVITY_CANCELLED',
  SYSTEM: 'SYSTEM',
} as const;
export type NotificationType = (typeof NotificationType)[keyof typeof NotificationType];

export const MessageType = {
  TEXT: 'TEXT',
  SYSTEM: 'SYSTEM',
} as const;
export type MessageType = (typeof MessageType)[keyof typeof MessageType];

export const VisibilityLevel = {
  PUBLIC: 'PUBLIC',
  NEIGHBOURS_ONLY: 'NEIGHBOURS_ONLY',
  PRIVATE: 'PRIVATE',
} as const;
export type VisibilityLevel = (typeof VisibilityLevel)[keyof typeof VisibilityLevel];

export const MessagePermission = {
  EVERYONE: 'EVERYONE',
  CONNECTIONS_ONLY: 'CONNECTIONS_ONLY',
  NOBODY: 'NOBODY',
} as const;
export type MessagePermission = (typeof MessagePermission)[keyof typeof MessagePermission];

export const ConnectionType = {
  PRIVATE: 'PRIVATE',
  GROUP: 'GROUP',
} as const;
export type ConnectionType = (typeof ConnectionType)[keyof typeof ConnectionType];

export const ConnectionStatus = {
  ACTIVE: 'ACTIVE',
  CLOSED: 'CLOSED',
} as const;
export type ConnectionStatus = (typeof ConnectionStatus)[keyof typeof ConnectionStatus];

export const DataSourceType = {
  GOVERNMENT_API: 'GOVERNMENT_API',
  USER_GENERATED: 'USER_GENERATED',
} as const;
export type DataSourceType = (typeof DataSourceType)[keyof typeof DataSourceType];

export const SyncStatus = {
  STARTED: 'STARTED',
  SUCCESS: 'SUCCESS',
  PARTIAL_SUCCESS: 'PARTIAL_SUCCESS',
  FAILED: 'FAILED',
} as const;
export type SyncStatus = (typeof SyncStatus)[keyof typeof SyncStatus];
