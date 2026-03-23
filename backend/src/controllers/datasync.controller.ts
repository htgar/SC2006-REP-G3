/**
 * GoJio Platform - DataSync Controller (admin use)
 * UC18: Retrieve Activity Data
 */
import { Request, Response, NextFunction } from 'express';
import { dataSyncService } from '../services/datasync.service';

export class DataSyncController {
  async triggerSync(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await dataSyncService.runSync();
      res.json({ message: 'Sync completed', ...result });
    } catch (err) { next(err); }
  }

  async getSyncLogs(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const logs = await dataSyncService.getSyncLogs();
      res.json(logs);
    } catch (err) { next(err); }
  }
}

export const dataSyncController = new DataSyncController();
