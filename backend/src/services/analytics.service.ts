/**
 * GoJio Platform - Analytics Service
 * UC17: View Analytics - FR 6.3.x metrics
 */

import { NotFoundError, AuthorizationError } from '../middleware/errorHandler';

export class AnalyticsService {
  constructor(private prisma: any) {}

  /**
   * UC17: Get analytics for an activity
   * FR 6.3.1-6.3.4
   */
  async getActivityAnalytics(activityId: number, organiserId: number): Promise<any> {
    const activity = await this.prisma.activity.findUnique({
      where: { id: activityId },
      select: { id: true, title: true, organiserId: true },
    });
    if (!activity) throw new NotFoundError('Activity');
    if (activity.organiserId !== organiserId) throw new AuthorizationError();

    const [totalViews, interestedCount, connectionsFormed, geoDistribution] = await Promise.all([
      // FR 6.3.1: Total views
      this.prisma.analyticsSnapshot.aggregate({
        where: { activityId },
        _sum: { viewCount: true },
      }),
      // FR 6.3.2: Interested users count
      this.prisma.interest.count({ where: { activityId, isActive: true } }),
      // FR 6.3.3: Neighbour groups formed
      this.prisma.connection.count({ where: { activityId } }),
      // FR 6.3.4: Geographic distribution
      this.prisma.interest.groupBy({
        by: ['participantId'],
        where: { activityId, isActive: true },
      }),
    ]);

    // Get planning areas for geo distribution
    const participantIds = geoDistribution.map((g: any) => g.participantId);
    const participants = await this.prisma.user.findMany({
      where: { id: { in: participantIds } },
      select: { planningArea: true },
    });

    const areaDistribution = participants.reduce((acc: Record<string, number>, p: any) => {
      acc[p.planningArea] = (acc[p.planningArea] || 0) + 1;
      return acc;
    }, {});

    // View trend (last 30 days)
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    const viewTrend = await this.prisma.analyticsSnapshot.findMany({
      where: { activityId, periodStart: { gte: thirtyDaysAgo } },
      orderBy: { periodStart: 'asc' },
      select: { periodStart: true, viewCount: true, interestCount: true },
    });

    return {
      activityId,
      activityTitle: activity.title,
      totalViews: totalViews._sum.viewCount || 0,
      interestedCount,
      connectionsFormed,
      geographicDistribution: areaDistribution,
      viewTrend,
    };
  }

  /**
   * Get summary analytics for all organiser activities
   */
  async getOrganiserSummary(organiserId: number): Promise<any[]> {
    const activities = await this.prisma.activity.findMany({
      where: { organiserId },
      select: {
        id: true,
        title: true,
        status: true,
        createdAt: true,
        _count: {
          select: {
            interests: { where: { isActive: true } },
            connections: true,
          },
        },
      },
    });

    const withViews = await Promise.all(
      activities.map(async (a: any) => {
        const viewAgg = await this.prisma.analyticsSnapshot.aggregate({
          where: { activityId: a.id },
          _sum: { viewCount: true },
        });
        return {
          activityId: a.id,
          activityTitle: a.title,
          status: a.status,
          createdAt: a.createdAt,
          totalViews: viewAgg._sum.viewCount || 0,
          interestedCount: a._count.interests,
          connectionsFormed: a._count.connections,
        };
      })
    );

    return withViews;
  }
}

import prisma from '../utils/prisma';
export const analyticsService = new AnalyticsService(prisma);
