/**
 * GoJio Platform - Shared Entity Interfaces
 * Based on Class Diagram Entity Layer
 */

import {
  UserRole,
  ActivityCategory,
  ActivityStatus,
  RequestStatus,
  NotificationType,
  MessageType,
  VisibilityLevel,
  MessagePermission,
  DataSourceType,
  ConnectionType,
  ConnectionStatus,
  SyncStatus,
} from './enums';

// TODO: Add validation decorators (class-validator) if needed
// TODO: Consider adding JSON serialization helpers

// =====================================================================
// USER ENTITIES
// =====================================================================

export interface IUser {
  userId: number;
  name: string;
  email: string;
  pwHash: string;
  role: UserRole;
  planningArea: string;
  profileVisibility: VisibilityLevel;
  messagePermission: MessagePermission;
  locationSharingEnabled: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface IParticipant extends IUser {
  interestPreferences: ActivityCategory[];
}

export interface IOrganiser extends IUser {
  organisationName: string;
  isVerified: boolean;
}

// =====================================================================
// ACTIVITY ENTITIES
// =====================================================================

export interface IActivity {
  activityId: number;
  title: string;
  description: string;
  category: ActivityCategory;
  address: string;
  startTime: Date;
  endTime: Date;
  externalLink: string;
  status: ActivityStatus;
  dataSourceType: DataSourceType;
  createdAt: Date;
  updatedAt: Date;
  organiserId: number;
  dataSourceId: number | null;
}

export interface IActivityImage {
  imageId: number;
  activityId: number;
  imageUrl: string;
  fileName: string;
}

export interface ICoordinate {
  latitude: number;
  longitude: number;
}

// =====================================================================
// CONNECTION ENTITIES
// =====================================================================

export interface IInterest {
  interestId: number;
  participantId: number;
  activityId: number;
  isActive: boolean;
}

export interface IConnectionRequest {
  requestId: number;
  senderId: number;
  receiverId: number;
  activityId: number;
  personalMessage: string;
  status: RequestStatus;
  createdAt: Date;
  respondedAt: Date | null;
  expiresAt: Date;
}

export interface IConnection {
  connectionId: number;
  activityId: number;
  createdFromRequestId: number;
  connectionType: ConnectionType;
  status: ConnectionStatus;
  createdAt: Date;
}

export interface IConnectionMember {
  connectionMemberId: number;
  connectionId: number;
  participantId: number;
  joinedAt: Date;
  leftAt: Date | null;
  isActive: boolean;
}

// =====================================================================
// MESSAGING ENTITIES
// =====================================================================

export interface IMessage {
  messageId: number;
  connectionId: number;
  senderId: number;
  content: string;
  sentAt: Date;
  deliveredAt: Date | null;
  messageType: MessageType;
}

export interface IMessageReceipt {
  receiptId: number;
  messageId: number;
  recipientId: number;
  deliveredAt: Date | null;
  readAt: Date | null;
}

// =====================================================================
// NOTIFICATION ENTITY
// =====================================================================

export interface INotification {
  notiId: number;
  recipientId: number;
  type: NotificationType;
  title: string;
  description: string;
  relatedActivityId: number | null;
  relatedConnectionId: number | null;
  relatedRequestId: number | null;
  relatedMessageId: number | null;
  isRead: boolean;
  createdAt: Date;
}

// =====================================================================
// SESSION ENTITY
// =====================================================================

export interface IUserSession {
  sessionId: string;
  userId: number;
  issuedAt: Date;
  expiresAt: Date;
  isActive: boolean;
}

// =====================================================================
// ANALYTICS ENTITY
// =====================================================================

export interface IAnalyticsSnapshot {
  snapshotId: number;
  activityId: number;
  periodStart: Date;
  periodEnd: Date;
  viewCount: number;
  interestCount: number;
  connectionCount: number;
  generatedAt: Date;
}

// =====================================================================
// DATA SYNC ENTITIES
// =====================================================================

export interface IDataSource {
  dataSourceId: number;
  type: DataSourceType;
  name: string;
  provider: string;
  baseUrl: string;
  lastSyncAt: Date | null;
  isActive: boolean;
}

export interface IActivityImportRecord {
  importRecordId: number;
  activityId: number;
  dataSourceId: number;
  externalItemId: string;
  lastImportedAt: Date;
  isCurrent: boolean;
}

export interface ISyncLog {
  syncLogId: number;
  dataSourceId: number;
  startedAt: Date;
  endedAt: Date | null;
  status: SyncStatus;
  recordsAdded: number;
  recordsUpdated: number;
  errorSummary: string | null;
}
