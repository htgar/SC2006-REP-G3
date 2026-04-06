/**
 * GoJio Platform - Activity Service
 * UC04: Browse, UC05: Filter, UC06: View Detail, UC14-16: Organiser CRUD
 */
import { NotFoundError, AuthorizationError, ValidationError } from '../middleware/errorHandler';

export class ActivityService {
  constructor(private prisma: any) {}

  /**
   * UC04/UC05: Browse & filter activities
   */
  async browse(criteria: {
    page?: number;
    limit?: number;
    category?: string;
    planningArea?: string;
    radiusKm?: number;
    latitude?: number;
    longitude?: number;
    hasInterestedNeighbours?: boolean;
    sortBy?: string;
    status?: string;
    source?: string;
  }): Promise<{ activities: any[]; total: number }> {
    const page = criteria.page || 1;
    const limit = criteria.limit || 1000;
    const skip = (page - 1) * limit;

    const where: any = {
      status: ActivityStatus.PUBLISHED,
      startTime: { gte: new Date() },
    };

    if (criteria.category) {
      where.category = criteria.category as ActivityCategory;
    }
    if (criteria.planningArea) {
      where.OR = [
        { planningArea: criteria.planningArea },
        { planningArea: null, organiser: { planningArea: criteria.planningArea } },
      ];
    }
    if (criteria.hasInterestedNeighbours) {
      where.interests = { some: { isActive: true } };
    }
    if (criteria.source) {
      if (criteria.source === 'user') {
        where.dataSourceType = DataSourceType.USER_GENERATED;
      } else {
        where.dataSource = { name: criteria.source };
      }
    }

    let orderBy: any = { createdAt: 'desc' };
    if (criteria.sortBy === 'popular') {
      orderBy = { interests: { _count: 'desc' } };
    } else if (criteria.sortBy === 'upcoming') {
      orderBy = { startTime: 'asc' };
    }

    const [activities, total] = await Promise.all([
      this.prisma.activity.findMany({
        where,
        skip,
        take: limit,
        orderBy,
        include: {
          images: true,
          organiser: { select: { id: true, name: true, planningArea: true } },
          _count: { select: { interests: { where: { isActive: true } } } },
          dataSource: { select: { name: true } },
        },
      }),
      this.prisma.activity.count({ where }),
    ]);

    // Radius filter (simple Haversine in JS since PostGIS may not be set up in dev)
    let result = activities;
    if (criteria.radiusKm && criteria.latitude && criteria.longitude) {
      result = activities.filter((a: any) =>
        this.haversineKm(criteria.latitude!, criteria.longitude!, a.latitude, a.longitude) <=
        criteria.radiusKm!
      );
    }

    return {
      activities: result.map((a: any) => this.formatActivity(a)),
      total,
    };
  }

  /**
   * UC06: Get single activity details
   */
  async getById(activityId: number, viewerId?: number): Promise<any> {
    const activity = await this.prisma.activity.findUnique({
      where: { id: activityId },
      include: {
        images: true,
        organiser: { select: { id: true, name: true, planningArea: true, isVerified: true } },
        _count: { select: { interests: { where: { isActive: true } } } },
        dataSource: { select: { name: true } },
        interests: {
          where: { isActive: true },
          include: {
            participant: {
              select: { id: true, planningArea: true, locationSharingEnabled: true },
            },
          },
        },
      },
    });

    if (!activity || activity.status === ActivityStatus.DRAFT) {
      throw new NotFoundError('Activity');
    }

    // Record view (analytics)
    this.recordView(activityId).catch(() => {});

    // Anonymise interested neighbours (NFR-12: only planning area)
    const interestedNeighbours = activity.interests
      .filter((i: any) => i.participant.locationSharingEnabled)
      .map((i: any) => ({
        planningArea: i.participant.planningArea,
        isCurrentUser: i.participantId === viewerId,
      }));

    return {
      ...this.formatActivity(activity),
      interestedNeighbours,
    };
  }

  /**
   * UC14: Create activity
   */
  async create(
    organiserId: number,
    data: {
      title: string;
      description: string;
      category: string;
      address: string;
      latitude: number;
      longitude: number;
      startTime: Date;
      endTime: Date;
      externalLink?: string;
      imageUrls?: string[];
      imageFileNames?: string[];
    }
  ): Promise<any> {
    if (data.externalLink) {
      this.validateExternalUrl(data.externalLink);
    }

    const organiser = await this.prisma.user.findUnique({
      where: { id: organiserId },
      select: { planningArea: true },
    });

    const activity = await this.prisma.activity.create({
      data: {
        title: data.title,
        description: data.description,
        category: data.category as ActivityCategory,
        address: data.address,
        latitude: data.latitude,
        longitude: data.longitude,
        planningArea: organiser?.planningArea || null,
        startTime: data.startTime,
        endTime: data.endTime,
        externalLink: data.externalLink,
        status: ActivityStatus.PUBLISHED, // FR 6.1.5: publish immediately
        organiserId,
        dataSourceType: DataSourceType.USER_GENERATED,
        images: data.imageUrls
          ? {
              create: data.imageUrls.map((url, i) => ({
                imageUrl: url,
                fileName: data.imageFileNames?.[i] || url,
              })),
            }
          : undefined,
      },
      include: { images: true, organiser: { select: { id: true, name: true } } },
    });

    // Auto-register organiser as participant so the event appears under "Events I've Joined"
    await this.prisma.interest.create({
      data: { participantId: organiserId, activityId: activity.id, isActive: true },
    });

    return this.formatActivity(activity);
  }

  /**
   * UC15: Update activity
   */
  async update(
    activityId: number,
    organiserId: number,
    data: Partial<{
      title: string;
      description: string;
      category: string;
      address: string;
      latitude: number;
      longitude: number;
      startTime: Date;
      endTime: Date;
      externalLink: string;
      status: string;
    }>,
    isAdmin = false
  ): Promise<any> {
    if (!isAdmin) await this.assertOwnership(activityId, organiserId);

    if (data.externalLink) this.validateExternalUrl(data.externalLink);

    const updated = await this.prisma.activity.update({
      where: { id: activityId },
      data: {
        ...data,
        category: data.category ? (data.category as ActivityCategory) : undefined,
        status: data.status ? (data.status as ActivityStatus) : undefined,
      },
      include: { images: true, organiser: { select: { id: true, name: true } } },
    });
    return this.formatActivity(updated);
  }

  /**
   * UC16: Delete activity
   */
  async delete(activityId: number, organiserId: number, isAdmin = false): Promise<void> {
    if (!isAdmin) await this.assertOwnership(activityId, organiserId);
    await this.prisma.activity.delete({ where: { id: activityId } });
  }

  /**
   * Get activities by organiser
   */
  async getByOrganiser(organiserId: number): Promise<any[]> {
    const activities = await this.prisma.activity.findMany({
      where: { organiserId },
      include: {
        images: true,
        _count: { select: { interests: { where: { isActive: true } } } },
      },
      orderBy: { createdAt: 'desc' },
    });
    return activities.map((a: any) => this.formatActivity(a));
  }

  /**
   * Get activities the current user has expressed active interest in
   */
  async getMyInterests(participantId: number): Promise<any[]> {
    const interests = await this.prisma.interest.findMany({
      where: { participantId, isActive: true },
      include: {
        activity: {
          include: {
            images: true,
            organiser: { select: { id: true, name: true, planningArea: true } },
            _count: { select: { interests: { where: { isActive: true } } } },
            dataSource: { select: { name: true } },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });
    return interests.map((i: any) => ({ ...this.formatActivity(i.activity), isInterested: true }));
  }

  /**
   * Count interested neighbours for an activity in a planning area
   */
  async getInterestedNeighboursCount(activityId: number, planningArea: string): Promise<number> {
    return this.prisma.interest.count({
      where: {
        activityId,
        isActive: true,
        participant: { planningArea },
      },
    });
  }

  private async recordView(activityId: number): Promise<void> {
    // Upsert today's analytics snapshot
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);

    const snapshot = await this.prisma.analyticsSnapshot.findFirst({
      where: { activityId, periodStart: today, periodEnd: tomorrow },
    });
    if (snapshot) {
      await this.prisma.analyticsSnapshot.update({
        where: { id: snapshot.id },
        data: { viewCount: { increment: 1 } },
      });
    } else {
      await this.prisma.analyticsSnapshot.create({
        data: { activityId, periodStart: today, periodEnd: tomorrow, viewCount: 1 },
      });
    }
  }

  private async assertOwnership(activityId: number, organiserId: number): Promise<void> {
    const activity = await this.prisma.activity.findUnique({ where: { id: activityId } });
    if (!activity) throw new NotFoundError('Activity');
    if (activity.organiserId !== organiserId) {
      throw new AuthorizationError('You do not own this activity');
    }
  }

  private validateExternalUrl(url: string): void {
    try {
      const parsed = new URL(url);
      if (!['http:', 'https:'].includes(parsed.protocol)) {
        throw new Error();
      }
    } catch {
      throw new ValidationError('External URL must be a valid HTTP/HTTPS link');
    }
  }

  private haversineKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371;
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;
    const a =
      Math.sin(dLat / 2) ** 2 +
      Math.cos((lat1 * Math.PI) / 180) * Math.cos((lat2 * Math.PI) / 180) * Math.sin(dLon / 2) ** 2;
    return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  }

  private formatActivity(a: any) {
    return {
      ...a,
      interestedCount: a._count?.interests ?? 0,
      _count: undefined,
      sourceName: a.dataSource?.name ?? (a.dataSourceType === DataSourceType.USER_GENERATED ? 'User Created' : null),
    };
  }
}

import prisma from '../utils/prisma';
import { ActivityCategory, ActivityStatus, DataSourceType } from '../types/prisma-enums';
export const activityService = new ActivityService(prisma);
