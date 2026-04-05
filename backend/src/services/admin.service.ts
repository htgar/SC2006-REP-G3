import prisma from '../utils/prisma';
import { ActivityStatus, DataSourceType } from '../types/prisma-enums';

export class AdminService {
  constructor(private prisma: any) {}

  private format(a: any) {
    return {
      ...a,
      interestedCount: a._count?.interests ?? 0,
      _count: undefined,
      sourceName: a.dataSource?.name ?? (a.dataSourceType === DataSourceType.USER_GENERATED ? 'User Created' : null),
    };
  }

  async listAllEvents(): Promise<any[]> {
    const events = await this.prisma.activity.findMany({
      include: {
        images: true,
        organiser: { select: { id: true, name: true, email: true, role: true } },
        _count: { select: { interests: { where: { isActive: true } } } },
        dataSource: { select: { name: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
    return events.map((a: any) => this.format(a));
  }

  async deleteEvent(activityId: number): Promise<void> {
    await this.prisma.activity.delete({ where: { id: activityId } });
  }

  async updateEventStatus(activityId: number, status: string): Promise<any> {
    return this.prisma.activity.update({
      where: { id: activityId },
      data: { status: status as ActivityStatus },
      include: {
        images: true,
        organiser: { select: { id: true, name: true, email: true, role: true } },
      },
    });
  }
}

export const adminService = new AdminService(prisma);
