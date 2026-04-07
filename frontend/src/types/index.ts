/**
 * Frontend type definitions — adapted from backend API responses
 * to match the shape the Figma components expect.
 */

import { resolveApiOrigin } from '../lib/api-url';

// ─── Domain types (used in components) ─────────────────────────────────────

export interface User {
  id: string;
  name: string;
  email: string;
  avatar: string;
  neighbourhood: string;   // planningArea from backend
  canManageEvents: boolean;
  role: 'USER' | 'ADMIN';
  interestPreferences?: string[];
  locationSharingEnabled?: boolean;
  profileVisibility?: string;
  messagePermission?: string;
}

export interface Activity {
  id: string;
  title: string;
  description: string;
  category: string;
  date: string;            // ISO date only e.g. "2026-03-15"
  time: string;            // display time e.g. "07:00"
  startTime: string;       // HH:MM
  endTime: string;         // HH:MM
  location: string;        // address
  neighbourhood: string;   // planning area
  coordinates: { lat: number; lng: number };
  organiserId: string;
  organiserName: string;
  organiserAvatar: string;
  maxParticipants: number;
  currentParticipants: number;  // interestedCount
  imageUrl: string;
  images?: string[];
  tags: string[];
  interestedUsers: string[];    // managed client-side; server checks isInterested
  isInterested?: boolean;       // server-derived
  externalLink?: string;
  status?: string;
  dataSourceType?: string;
  sourceName?: string;
}

export interface Connection {
  id: string;
  activityId: string;
  activityTitle: string;
  activityCategory: string;
  members: ConnectionMember[];
  lastMessage?: MessageItem;
  unreadCount: number;
}

export interface ConnectionMember {
  id: string;
  name: string;
  planningArea: string;
}

export interface MessageItem {
  id: string;
  connectionId: string;
  senderId: string;
  senderName: string;
  senderPlanningArea: string;
  content: string;
  sentAt: Date;
  isCurrentUser?: boolean;
}

export interface Notification {
  id: string;
  type: 'connection' | 'activity' | 'message' | 'interest' | 'CONNECTION_REQUEST' | 'REQUEST_ACCEPTED' | 'REQUEST_DECLINED' | 'INTEREST_MATCH' | 'ACTIVITY_UPDATE' | 'ACTIVITY_CANCELLED' | 'MESSAGE' | 'SYSTEM';
  title: string;
  message: string;         // description from backend
  timestamp: Date;
  read: boolean;
  activityId?: string;
  connectionId?: string;
  requestId?: string;
}

export interface AnalyticsSummary {
  activityId: string;
  activityTitle: string;
  totalViews: number;
  interestedCount: number;
  connectionsFormed: number;
  geographicDistribution: Record<string, number>;
  viewTrend: { periodStart: string; viewCount: number }[];
}

// ─── API request/response shapes ────────────────────────────────────────────

export interface LoginRequest { email: string; password: string; }
export interface LoginChallengeResponse {
  challengeId: string;
  expiresAt: string;
  deliveryTarget: string;
  resendAfterSeconds: number;
}
export interface VerifyOtpRequest { challengeId: string; otpCode: string; }
export interface ResendOtpRequest { challengeId: string; }
export interface RegisterRequest {
  email: string; password: string; name: string;
  planningArea: string;
  interestPreferences?: string[];
  locationSharingEnabled?: boolean;
}

export interface PaginatedResponse<T> {
  activities: T[];
  total: number;
}

export interface ActivityFilterParams {
  page?: number;
  limit?: number;
  category?: string;
  planningArea?: string;
  radiusKm?: number;
  latitude?: number;
  longitude?: number;
  hasInterestedNeighbours?: boolean;
  sortBy?: 'popular' | 'upcoming' | 'recent';
  source?: string;
}

// ─── Mapping helpers ─────────────────────────────────────────────────────────

export function mapBackendUser(raw: any): User {
  return {
    id: String(raw.id),
    name: raw.name,
    email: raw.email,
    avatar: `https://ui-avatars.com/api/?name=${encodeURIComponent(raw.name)}&background=5661f6&color=fff&size=150`,
    neighbourhood: raw.planningArea || 'Singapore',
    canManageEvents: raw.role === 'USER' || raw.role === 'ADMIN',
    role: raw.role,
    interestPreferences: raw.interestPreferences,
    locationSharingEnabled: raw.locationSharingEnabled,
    profileVisibility: raw.profileVisibility,
    messagePermission: raw.messagePermission,
  };
}

const API_BASE = resolveApiOrigin();

function prefixUpload(url: string | undefined): string | undefined {
  if (!url) return undefined;
  return url.startsWith('/uploads/') ? `${API_BASE}${url}` : url;
}

export function getActivityFallback(activity: { sourceName?: string; category?: string }): string {
  if (activity.sourceName === 'The Kallang Events') return '/thekallang-logo.jpg';
  if (activity.sourceName === 'Esplanade Events') return '/esplanade-logo.png';
  if (activity.sourceName === 'Eventbrite Singapore Events') return '/eventbrite-logo.png';
  if (activity.sourceName === 'SG Culture Pass') return '/culturepass-logo.png';
  return getDefaultImage(activity.category || '');
}

export function mapBackendActivity(raw: any): Activity {
  const startDate = new Date(raw.startTime);
  const endDate = new Date(raw.endTime);
  const pad = (n: number) => String(n).padStart(2, '0');
  const isUserGenerated = raw.dataSourceType === 'USER_GENERATED';

  // Convert UTC → SGT using fixed +8h offset. Singapore has no DST so this is
  // always correct, and avoids Intl/ICU timezone database issues on Linux.
  const SGT_OFFSET = 8 * 60 * 60 * 1000;
  const startSGT = new Date(startDate.getTime() + SGT_OFFSET);
  const endSGT = new Date(endDate.getTime() + SGT_OFFSET);

  // Use the SGT date string to avoid date shifting across midnight
  const dateStr = startSGT.toISOString().slice(0, 10);

  // Scrapers store UTC midnight to signal "time unknown"; user events are stored as UTC and need SGT conversion
  const timeUnknown = !isUserGenerated &&
    startDate.getUTCHours() === 0 && startDate.getUTCMinutes() === 0;

  let startTimeStr = '', endTimeStr = '';
  if (!timeUnknown) {
    if (isUserGenerated) {
      startTimeStr = startSGT.toISOString().slice(11, 16);
      endTimeStr = endSGT.toISOString().slice(11, 16);
    } else {
      startTimeStr = `${pad(startDate.getUTCHours())}:${pad(startDate.getUTCMinutes())}`;
      endTimeStr = `${pad(endDate.getUTCHours())}:${pad(endDate.getUTCMinutes())}`;
    }
  }

  const categoryMap: Record<string, string> = {
    SPORTS: 'Sports', ARTS: 'Arts', CULTURE: 'Culture', FOOD: 'Food',
    WELLNESS: 'Wellness', EDUCATION: 'Education', VOLUNTEERING: 'Volunteering',
    FAMILY: 'Family', OTHER: 'Community',
  };

  return {
    id: String(raw.id),
    title: raw.title,
    description: raw.description,
    category: categoryMap[raw.category] || raw.category,
    date: dateStr,
    time: startTimeStr,
    startTime: startTimeStr,
    endTime: endTimeStr,
    location: raw.address,
    neighbourhood: raw.planningArea || raw.organiser?.planningArea || extractPlanningArea(raw.address),
    coordinates: { lat: raw.latitude ?? 1.3521, lng: raw.longitude ?? 103.8198 },
    organiserId: String(raw.organiser?.id || raw.organiserId || 0),
    organiserName: raw.organiser?.name || 'GoJio',
    organiserAvatar: raw.organiser
      ? `https://ui-avatars.com/api/?name=${encodeURIComponent(raw.organiser.name)}&background=5661f6&color=fff&size=150`
      : 'https://ui-avatars.com/api/?name=GoJio&background=5661f6&color=fff&size=150',
    maxParticipants: raw.maxParticipants || 99,
    currentParticipants: raw.interestedCount ?? raw._count?.interests ?? 0,
    imageUrl: prefixUpload(raw.images?.[0]?.imageUrl) ||
      (raw.sourceName === 'The Kallang Events' ? '/thekallang-logo.jpg' :
      raw.sourceName === 'Esplanade Events' ? '/esplanade-logo.png' :
      raw.sourceName === 'Eventbrite Singapore Events' ? '/eventbrite-logo.png' :
      raw.sourceName === 'SG Culture Pass' ? '/culturepass-logo.png' :
      getDefaultImage(raw.category)),
    images: raw.images?.map((i: any) => prefixUpload(i.imageUrl) || '') || [],
    tags: [categoryMap[raw.category] || raw.category],
    interestedUsers: [],    // populated client-side via isInterested flag
    isInterested: raw.isInterested,
    externalLink: raw.externalLink,
    status: raw.status,
    dataSourceType: raw.dataSourceType,
    sourceName: raw.sourceName,
  };
}

function extractPlanningArea(address: string): string {
  if (!address) return 'Singapore';
  const areas = ['Toa Payoh', 'Bishan', 'Hougang', 'Tampines', 'Bedok', 'Jurong', 'Woodlands',
    'Yishun', 'Ang Mo Kio', 'Bukit Batok', 'Clementi', 'Marine Parade', 'Queenstown',
    'Novena', 'Punggol', 'Sengkang', 'Serangoon', 'Geylang', 'Kallang'];
  const found = areas.find(a => address.includes(a));
  return found || 'Singapore';
}

function getDefaultImage(category: string): string {
  const images: Record<string, string> = {
    SPORTS: 'https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?w=800',
    ARTS: 'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?w=800',
    CULTURE: 'https://images.unsplash.com/photo-1518998053901-5348d3961a04?w=800',
    FOOD: 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800',
    WELLNESS: 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800',
    EDUCATION: 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=800',
    FAMILY: 'https://images.unsplash.com/photo-1536640712-4d4c36ff0e4e?w=800',
  };
  return images[category] || 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800';
}
