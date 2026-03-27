import { Request, Response, NextFunction } from 'express';
import { adminService } from '../services/admin.service';

export class AdminController {
  async listEvents(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const events = await adminService.listAllEvents();
      res.json(events);
    } catch (err) { next(err); }
  }

  async deleteEvent(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.activityId);
      await adminService.deleteEvent(activityId);
      res.json({ message: 'Event deleted by admin' });
    } catch (err) { next(err); }
  }

  async updateEventStatus(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.activityId);
      const { status } = req.body;
      const updated = await adminService.updateEventStatus(activityId, status);
      res.json(updated);
    } catch (err) { next(err); }
  }
}

export const adminController = new AdminController();
