/**
 * GoJio Platform - Access Control Controller
 * Role-based authorization helpers
 */
import { Request, Response, NextFunction } from 'express';
import { AuthorizationError, AuthenticationError } from '../middleware/errorHandler';
import prisma from '../utils/prisma';

export class AccessControlController {}
export const accessControlController = new AccessControlController();

export const requireOrganiserRole = (req: Request, res: Response, next: NextFunction): void => {
  if (!req.user) return next(new AuthenticationError());
  if (req.user.role !== 'ORGANISER') {
    return next(new AuthorizationError('Only organisers can perform this action'));
  }
  next();
};

export const requireAdminRole = (req: Request, res: Response, next: NextFunction): void => {
  if (!req.user) return next(new AuthenticationError());
  if (req.user.role !== 'ADMIN') {
    return next(new AuthorizationError('Admin access required'));
  }
  next();
};

export const requireActivityOwnership = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
  try {
    if (!req.user) return next(new AuthenticationError());
    const activityId = parseInt(req.params.id || req.params.activityId);
    const activity = await prisma.activity.findUnique({ where: { id: activityId } });
    if (!activity) { res.status(404).json({ code: 'NOT_FOUND', message: 'Activity not found' }); return; }
    if (activity.organiserId !== req.user.userId && req.user.role !== 'ADMIN') {
      return next(new AuthorizationError('You do not own this activity'));
    }
    next();
  } catch (err) { next(err); }
};
