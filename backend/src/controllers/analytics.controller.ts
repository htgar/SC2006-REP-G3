/**
 * GoJio Platform - Analytics Controller
 * UC17: View Analytics
 */
import { Request, Response, NextFunction } from 'express';
import { analyticsService } from '../services/analytics.service';

export class AnalyticsController {
  async getActivityAnalytics(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const data = await analyticsService.getActivityAnalytics(
        parseInt(req.params.activityId), req.user!.userId
      );
      res.json(data);
    } catch (err) { next(err); }
  }

  async getOrganiserSummary(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const data = await analyticsService.getOrganiserSummary(req.user!.userId);
      res.json(data);
    } catch (err) { next(err); }
  }
}

export const analyticsController = new AnalyticsController();
