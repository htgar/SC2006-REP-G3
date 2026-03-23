/**
 * GoJio Platform - Message Service
 * UC11: Send Message, UC12: View Messages
 * NFR-6: Deliver within 2 seconds via WebSocket
 */
import prisma from '../utils/prisma';
import { MessageType } from '../types/prisma-enums';
import { AuthorizationError, ValidationError } from '../middleware/errorHandler';

const MAX_MESSAGE_LENGTH = 2000;

export class MessageService {
  constructor(private prisma: any) {}

  /**
   * Verify user is a member of a connection
   */
  async assertMembership(connectionId: number, userId: number): Promise<void> {
    const member = await this.prisma.connectionMember.findFirst({
      where: { connectionId, participantId: userId, isActive: true },
    });
    if (!member) throw new AuthorizationError('You are not a member of this conversation');
  }

  /**
   * UC11: Send a message
   */
  async sendMessage(
    connectionId: number,
    senderId: number,
    content: string
  ): Promise<any> {
    if (!content || content.trim().length === 0) {
      throw new ValidationError('Message cannot be empty');
    }
    if (content.length > MAX_MESSAGE_LENGTH) {
      throw new ValidationError(`Message cannot exceed ${MAX_MESSAGE_LENGTH} characters`);
    }

    await this.assertMembership(connectionId, senderId);

    // Get all other members for receipts
    const members = await this.prisma.connectionMember.findMany({
      where: { connectionId, isActive: true, participantId: { not: senderId } },
    });

    const message = await this.prisma.message.create({
      data: {
        connectionId,
        senderId,
        content: content.trim(),
        messageType: MessageType.TEXT,
        deliveredAt: new Date(),
        receipts: {
          create: members.map((m: any) => ({ recipientId: m.participantId })),
        },
      },
      include: {
        sender: { select: { id: true, name: true, planningArea: true } },
        receipts: true,
      },
    });

    return message;
  }

  /**
   * UC12: Get conversation messages with pagination
   */
  async getMessages(
    connectionId: number,
    userId: number,
    page = 1,
    limit = 50
  ): Promise<{ messages: any[]; total: number }> {
    await this.assertMembership(connectionId, userId);

    const skip = (page - 1) * limit;
    const [messages, total] = await Promise.all([
      this.prisma.message.findMany({
        where: { connectionId },
        skip,
        take: limit,
        orderBy: { sentAt: 'asc' },
        include: {
          sender: { select: { id: true, name: true, planningArea: true } },
          receipts: { where: { recipientId: userId } },
        },
      }),
      this.prisma.message.count({ where: { connectionId } }),
    ]);

    // Mark as read
    await this.markAsRead(connectionId, userId).catch(() => {});

    return { messages, total };
  }

  /**
   * UC12: Mark messages as read (FR 5.2.6)
   */
  async markAsRead(connectionId: number, userId: number): Promise<void> {
    await this.prisma.messageReceipt.updateMany({
      where: {
        message: { connectionId },
        recipientId: userId,
        readAt: null,
      },
      data: { readAt: new Date() },
    });
  }

  /**
   * Get unread message count across all connections
   */
  async getUnreadCount(userId: number): Promise<number> {
    return this.prisma.messageReceipt.count({
      where: { recipientId: userId, readAt: null, message: { messageType: 'TEXT' } },
    });
  }

  /**
   * Get conversations list for a user (UC12)
   */
  async getConversations(userId: number): Promise<any[]> {
    const connections = await this.prisma.connection.findMany({
      where: {
        members: { some: { participantId: userId, isActive: true } },
        status: 'ACTIVE',
      },
      include: {
        activity: { select: { id: true, title: true, category: true } },
        members: {
          where: { isActive: true },
          include: { participant: { select: { id: true, name: true, planningArea: true } } },
        },
        messages: {
          orderBy: { sentAt: 'desc' },
          take: 1,
          include: { sender: { select: { id: true, name: true } } },
        },
      },
    });

    // Attach unread count per conversation
    const withUnread = await Promise.all(
      connections.map(async (conn: any) => {
        const unreadCount = await this.prisma.messageReceipt.count({
          where: { message: { connectionId: conn.id, messageType: 'TEXT' }, recipientId: userId, readAt: null },
        });
        return { ...conn, unreadCount };
      })
    );

    return withUnread;
  }
}

export const messageService = new MessageService(prisma);
