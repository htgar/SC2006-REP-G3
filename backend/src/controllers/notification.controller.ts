/**
 * GoJio Platform - Notification Controller
 * UC13: View Notifications
 */
import { Request, Response, NextFunction } from 'express';
import { notificationService } from '../services/notification.service';
import { io } from '../index';
import { emitBadgeUpdate } from '../websocket';

export class NotificationController {
  async getNotifications(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const page = req.query.page ? parseInt(req.query.page as string) : 1;
      const result = await notificationService.getForUser(req.user!.userId, page);
      res.json(result);
    } catch (err) { next(err); }
  }

  async markAsRead(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      await notificationService.markAsRead(parseInt(req.params.id), req.user!.userId);
      const badges = await notificationService.getBadgeCounts(req.user!.userId);
      emitBadgeUpdate(io, req.user!.userId, badges);
      res.json({ message: 'Notification marked as read' });
    } catch (err) { next(err); }
  }

  async markAllAsRead(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      await notificationService.markAllAsRead(req.user!.userId);
      const badges = await notificationService.getBadgeCounts(req.user!.userId);
      emitBadgeUpdate(io, req.user!.userId, badges);
      res.json({ message: 'All notifications marked as read' });
    } catch (err) { next(err); }
  }

  async getBadgeCounts(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const badges = await notificationService.getBadgeCounts(req.user!.userId);
      res.json(badges);
    } catch (err) { next(err); }
  }
}

export const notificationController = new NotificationController();
