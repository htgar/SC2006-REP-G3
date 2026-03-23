/**
 * GoJio Platform - Notification Service
 * UC13: View Notifications, FR 5.2.x: Badges and real-time updates
 */
import { NotFoundError } from '../middleware/errorHandler';

export class NotificationService {
  constructor(private prisma: any) {}

  /**
   * Create a notification
   */
  async create(data: {
    recipientId: number;
    type: NotificationType;
    title: string;
    description: string;
    relatedActivityId?: number;
    relatedConnectionId?: number;
    relatedRequestId?: number;
    relatedMessageId?: number;
  }): Promise<any> {
    return this.prisma.notification.create({ data });
  }

  /**
   * UC13: Get notifications for a user
   */
  async getForUser(userId: number, page = 1, limit = 30): Promise<{ notifications: any[]; total: number; unreadCount: number }> {
    const skip = (page - 1) * limit;
    const [notifications, total, unreadCount] = await Promise.all([
      this.prisma.notification.findMany({
        where: { recipientId: userId },
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.notification.count({ where: { recipientId: userId } }),
      this.prisma.notification.count({ where: { recipientId: userId, isRead: false } }),
    ]);
    return { notifications, total, unreadCount };
  }

  /**
   * UC13: Mark notification as read (FR 5.2.6)
   */
  async markAsRead(notificationId: number, userId: number): Promise<void> {
    const notif = await this.prisma.notification.findUnique({ where: { id: notificationId } });
    if (!notif || notif.recipientId !== userId) throw new NotFoundError('Notification');
    await this.prisma.notification.update({
      where: { id: notificationId },
      data: { isRead: true },
    });
  }

  /**
   * Mark all notifications as read
   */
  async markAllAsRead(userId: number): Promise<void> {
    await this.prisma.notification.updateMany({
      where: { recipientId: userId, isRead: false },
      data: { isRead: true },
    });
  }

  /**
   * Get badge counts for a user (FR 5.2.1, 5.2.2)
   */
  async getBadgeCounts(userId: number): Promise<{ messages: number; requests: number; notifications: number }> {
    const [messages, requests, notifications] = await Promise.all([
      this.prisma.messageReceipt.count({ where: { recipientId: userId, readAt: null, message: { messageType: 'TEXT' } } }),
      this.prisma.connectionRequest.count({ where: { receiverId: userId, status: 'PENDING' } }),
      this.prisma.notification.count({ where: { recipientId: userId, isRead: false } }),
    ]);
    return { messages, requests, notifications };
  }

  // Factory methods for common notification types

  async notifyConnectionRequest(receiverId: number, senderPlanningArea: string, activityTitle: string, requestId: number, activityId: number): Promise<any> {
    return this.create({
      recipientId: receiverId,
      type: NotificationType.CONNECTION_REQUEST,
      title: 'New Connection Request',
      description: `A neighbour from ${senderPlanningArea} wants to connect for "${activityTitle}"`,
      relatedActivityId: activityId,
      relatedRequestId: requestId,
    });
  }

  async notifyRequestAccepted(senderId: number, activityTitle: string, requestId: number, connectionId: number, activityId: number): Promise<any> {
    return this.create({
      recipientId: senderId,
      type: NotificationType.REQUEST_ACCEPTED,
      title: 'Connection Accepted!',
      description: `Your connection request for "${activityTitle}" was accepted. You can now chat!`,
      relatedActivityId: activityId,
      relatedRequestId: requestId,
      relatedConnectionId: connectionId,
    });
  }

  async notifyRequestDeclined(senderId: number, activityTitle: string, requestId: number, activityId: number): Promise<any> {
    return this.create({
      recipientId: senderId,
      type: NotificationType.REQUEST_DECLINED,
      title: 'Connection Declined',
      description: `Your connection request for "${activityTitle}" was declined.`,
      relatedActivityId: activityId,
      relatedRequestId: requestId,
    });
  }

  async notifyNewMessage(recipientId: number, senderPlanningArea: string, connectionId: number, messageId: number): Promise<any> {
    return this.create({
      recipientId,
      type: NotificationType.MESSAGE,
      title: 'New Message',
      description: `You have a new message from a neighbour in ${senderPlanningArea}`,
      relatedConnectionId: connectionId,
      relatedMessageId: messageId,
    });
  }

  async notifyInterestMatch(userId: number, activityTitle: string, activityId: number): Promise<any> {
    return this.create({
      recipientId: userId,
      type: NotificationType.INTEREST_MATCH,
      title: 'New Interested Neighbour!',
      description: `Someone else is interested in "${activityTitle}". Connect with them!`,
      relatedActivityId: activityId,
    });
  }

  async notifyActivityCancelled(userId: number, activityTitle: string, activityId: number): Promise<any> {
    return this.create({
      recipientId: userId,
      type: NotificationType.ACTIVITY_CANCELLED,
      title: 'Activity Cancelled',
      description: `"${activityTitle}" has been cancelled by the organiser.`,
      relatedActivityId: activityId,
    });
  }
}

import prisma from '../utils/prisma';
import { NotificationType } from '../types/prisma-enums';
export const notificationService = new NotificationService(prisma);
