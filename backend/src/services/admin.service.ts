import prisma from '../utils/prisma';
import { ActivityStatus } from '../types/prisma-enums';

export class AdminService {
  constructor(private prisma: any) {}

  async listAllEvents(): Promise<any[]> {
    return this.prisma.activity.findMany({
      include: {
        images: true,
        organiser: { select: { id: true, name: true, email: true, role: true } },
        _count: { select: { interests: { where: { isActive: true } } } },
      },
      orderBy: { createdAt: 'desc' },
    });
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
