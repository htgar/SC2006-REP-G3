/**
 * GoJio Platform - Shared Enumerations
 * Based on Class Diagram Enumerations package
 */

// TODO: Review and finalize enum values with team

export enum UserRole {
  PARTICIPANT = 'PARTICIPANT',
  ORGANISER = 'ORGANISER',
  ADMIN = 'ADMIN',
}

export enum ActivityCategory {
  SPORTS = 'SPORTS',
  ARTS = 'ARTS',
  CULTURE = 'CULTURE',
  FOOD = 'FOOD',
  WELLNESS = 'WELLNESS',
  EDUCATION = 'EDUCATION',
  VOLUNTEERING = 'VOLUNTEERING',
  FAMILY = 'FAMILY',
  OTHER = 'OTHER',
}

export enum ActivityStatus {
  DRAFT = 'DRAFT',
  PUBLISHED = 'PUBLISHED',
  CANCELLED = 'CANCELLED',
  COMPLETED = 'COMPLETED',
}

export enum RequestStatus {
  PENDING = 'PENDING',
  ACCEPTED = 'ACCEPTED',
  DECLINED = 'DECLINED',
  CANCELLED = 'CANCELLED',
  EXPIRED = 'EXPIRED',
}

export enum NotificationType {
  MESSAGE = 'MESSAGE',
  CONNECTION_REQUEST = 'CONNECTION_REQUEST',
  REQUEST_ACCEPTED = 'REQUEST_ACCEPTED',
  REQUEST_DECLINED = 'REQUEST_DECLINED',
  INTEREST_MATCH = 'INTEREST_MATCH',
  ACTIVITY_UPDATE = 'ACTIVITY_UPDATE',
  ACTIVITY_CANCELLED = 'ACTIVITY_CANCELLED',
  SYSTEM = 'SYSTEM',
}

export enum MessageType {
  TEXT = 'TEXT',
  SYSTEM = 'SYSTEM',
}

export enum VisibilityLevel {
  PUBLIC = 'PUBLIC',
  NEIGHBOURS_ONLY = 'NEIGHBOURS_ONLY',
  PRIVATE = 'PRIVATE',
}

export enum MessagePermission {
  EVERYONE = 'EVERYONE',
  CONNECTIONS_ONLY = 'CONNECTIONS_ONLY',
  NOBODY = 'NOBODY',
}

export enum ViewMode {
  MAP = 'MAP',
  LIST = 'LIST',
}

export enum SyncStatus {
  STARTED = 'STARTED',
  SUCCESS = 'SUCCESS',
  PARTIAL_SUCCESS = 'PARTIAL_SUCCESS',
  FAILED = 'FAILED',
}

export enum DataSourceType {
  GOVERNMENT_API = 'GOVERNMENT_API',
  USER_GENERATED = 'USER_GENERATED',
}

export enum ConnectionType {
  PRIVATE = 'PRIVATE',
  GROUP = 'GROUP',
}

export enum ConnectionStatus {
  ACTIVE = 'ACTIVE',
  CLOSED = 'CLOSED',
}

export enum SortOption {
  NEAREST = 'NEAREST',
  SOONEST = 'SOONEST',
  MOST_POPULAR = 'MOST_POPULAR',
  NEWEST = 'NEWEST',
}

export enum ExportFormat {
  CSV = 'CSV',
  PDF = 'PDF',
}
