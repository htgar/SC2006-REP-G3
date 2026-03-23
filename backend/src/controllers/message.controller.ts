/**
 * GoJio Platform - Message Controller
 * UC11: Send Message, UC12: View Messages
 */
import { Request, Response, NextFunction } from 'express';
import { messageService } from '../services/message.service';
import { notificationService } from '../services/notification.service';
import { io } from '../index';
import { emitMessage, emitNotification, emitBadgeUpdate } from '../websocket';
import prisma from '../utils/prisma';

export class MessageController {
  /** UC12: Get conversations list */
  async getConversations(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const conversations = await messageService.getConversations(req.user!.userId);
      res.json(conversations);
    } catch (err) { next(err); }
  }

  /** UC12: Get messages for a conversation */
  async getMessages(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const connectionId = parseInt(req.params.connectionId);
      const page = req.query.page ? parseInt(req.query.page as string) : 1;
      const limit = req.query.limit ? parseInt(req.query.limit as string) : 50;
      const result = await messageService.getMessages(connectionId, req.user!.userId, page, limit);
      res.json(result);
    } catch (err) { next(err); }
  }

  /** UC11: Send a message */
  async sendMessage(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const connectionId = parseInt(req.params.connectionId);
      const { content } = req.body;
      const message = await messageService.sendMessage(connectionId, req.user!.userId, content);

      // Emit via WebSocket (NFR-6: within 2 seconds)
      emitMessage(io, connectionId, {
        messageId: message.id,
        senderId: message.senderId,
        content: message.content,
        sentAt: message.sentAt,
      });

      // Notify offline members
      const members = await prisma.connectionMember.findMany({
        where: { connectionId, isActive: true, participantId: { not: req.user!.userId } },
        select: { participantId: true },
      });
      const sender = await prisma.user.findUnique({
        where: { id: req.user!.userId }, select: { planningArea: true }
      });

      for (const m of members) {
        if (sender) {
          const notif = await notificationService.notifyNewMessage(
            m.participantId, sender.planningArea, connectionId, message.id
          );
          emitNotification(io, m.participantId, notif);
          const badges = await notificationService.getBadgeCounts(m.participantId);
          emitBadgeUpdate(io, m.participantId, badges);
        }
      }

      res.status(201).json(message);
    } catch (err) { next(err); }
  }

  /** UC12: Mark messages as read (FR 5.2.6) */
  async markAsRead(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const connectionId = parseInt(req.params.connectionId);
      await messageService.markAsRead(connectionId, req.user!.userId);
      // Update badges
      const badges = await notificationService.getBadgeCounts(req.user!.userId);
      emitBadgeUpdate(io, req.user!.userId, badges);
      res.json({ message: 'Messages marked as read' });
    } catch (err) { next(err); }
  }

  /** Get unread message count */
  async getUnreadCount(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const count = await messageService.getUnreadCount(req.user!.userId);
      res.json({ unreadCount: count });
    } catch (err) { next(err); }
  }
}

export const messageController = new MessageController();
