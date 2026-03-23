/**
 * GoJio Platform - API Request/Response Types
 * Shared between frontend and backend
 */

import {
  ActivityCategory,
  SortOption,
  VisibilityLevel,
  MessagePermission,
  UserRole,
} from './enums';

// TODO: Add pagination types
// TODO: Add error response types
// TODO: Add WebSocket event types

// =====================================================================
// AUTHENTICATION
// =====================================================================

export interface RegisterRequest {
  email: string;
  password: string;
  confirmPassword: string;
  name: string;
  role: UserRole;
  planningArea: string;
  interestPreferences?: ActivityCategory[];
  locationSharingEnabled?: boolean;
}

export interface LoginRequest {
  email: string;
  password: string;
}

export interface AuthResponse {
  token: string;
  user: UserPublicProfile;
}

// =====================================================================
// USER PROFILES
// =====================================================================

export interface UserPublicProfile {
  userId: number;
  name: string;
  role: UserRole;
  planningArea: string;
  // Note: Email excluded for privacy
}

export interface UserPrivateProfile extends UserPublicProfile {
  email: string;
  profileVisibility: VisibilityLevel;
  messagePermission: MessagePermission;
  locationSharingEnabled: boolean;
  interestPreferences?: ActivityCategory[];
}

export interface UpdateProfileRequest {
  name?: string;
  planningArea?: string;
  interestPreferences?: ActivityCategory[];
}

export interface UpdatePrivacyRequest {
  profileVisibility?: VisibilityLevel;
  messagePermission?: MessagePermission;
  locationSharingEnabled?: boolean;
}

// =====================================================================
// ACTIVITIES
// =====================================================================

export interface ActivityFilterParams {
  category?: ActivityCategory;
  planningArea?: string;
  radiusKm?: number;
  latitude?: number;
  longitude?: number;
  hasInterestedNeighbours?: boolean;
  sortBy?: SortOption;
  page?: number;
  limit?: number;
}

export interface ActivitySummary {
  activityId: number;
  title: string;
  category: ActivityCategory;
  address: string;
  startTime: Date;
  latitude: number;
  longitude: number;
  interestedCount: number;
  imageUrl?: string;
}

export interface ActivityDetail extends ActivitySummary {
  description: string;
  endTime: Date;
  externalLink: string;
  images: string[];
  interestedNeighbours: NeighbourSummary[];
}

export interface CreateActivityRequest {
  title: string;
  description: string;
  category: ActivityCategory;
  address: string;
  latitude: number;
  longitude: number;
  startTime: Date;
  endTime: Date;
  externalLink?: string;
}

export interface UpdateActivityRequest extends Partial<CreateActivityRequest> {}

// =====================================================================
// CONNECTIONS
// =====================================================================

export interface NeighbourSummary {
  participantId: number;
  planningArea: string;
  commonInterestCount: number;
  interestedSince: Date;
}

export interface SendConnectionRequestPayload {
  receiverId: number;
  activityId: number;
  personalMessage?: string;
}

export interface ConnectionRequestSummary {
  requestId: number;
  senderPlanningArea: string;
  activityTitle: string;
  personalMessage: string;
  createdAt: Date;
}

export interface ConnectionSummary {
  connectionId: number;
  activityTitle: string;
  memberCount: number;
  lastMessageAt: Date | null;
}

// =====================================================================
// MESSAGES
// =====================================================================

export interface SendMessageRequest {
  connectionId: number;
  content: string;
}

export interface MessageSummary {
  messageId: number;
  senderId: number;
  senderName: string;
  content: string;
  sentAt: Date;
  isOwnMessage: boolean;
}

export interface ConversationPreview {
  connectionId: number;
  activityTitle: string;
  participants: string[];
  lastMessage: string;
  lastMessageAt: Date;
  unreadCount: number;
}

// =====================================================================
// NOTIFICATIONS
// =====================================================================

export interface NotificationSummary {
  notiId: number;
  type: string;
  title: string;
  description: string;
  isRead: boolean;
  createdAt: Date;
  actionUrl?: string;
}

// =====================================================================
// ANALYTICS (Organiser)
// =====================================================================

export interface ActivityAnalytics {
  activityId: number;
  title: string;
  viewCount: number;
  interestCount: number;
  connectionCount: number;
  geographicDistribution: Record<string, number>;
}

// =====================================================================
// PAGINATION
// =====================================================================

export interface PaginatedResponse<T> {
  data: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

// =====================================================================
// ERROR RESPONSES
// =====================================================================

export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, string[]>;
}
