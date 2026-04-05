/**
 * GoJio Platform - Activity Controller
 * UC04-06: Browse/Filter/View, UC14-16: Organiser CRUD
 */
import { Request, Response, NextFunction } from 'express';
import { activityService } from '../services/activity.service';
import { notificationService } from '../services/notification.service';
import { io } from '../index';
import { emitNotification } from '../websocket';
import prisma from '../utils/prisma';
import path from 'path';

export class ActivityController {
  /** UC04/UC05: Browse + filter activities */
  async browse(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { page, limit, category, planningArea, radiusKm, latitude, longitude,
              hasInterestedNeighbours, sortBy, source } = req.query as any;
      const result = await activityService.browse({
        page: page ? parseInt(page) : 1,
        limit: limit ? parseInt(limit) : undefined,
        category,
        planningArea,
        radiusKm: radiusKm ? parseFloat(radiusKm) : undefined,
        latitude: latitude ? parseFloat(latitude) : undefined,
        longitude: longitude ? parseFloat(longitude) : undefined,
        hasInterestedNeighbours: hasInterestedNeighbours === 'true',
        sortBy,
        source,
      });
      res.json(result);
    } catch (err) { next(err); }
  }

  /** UC06: View activity details */
  async getById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.id);
      const viewerId = req.user?.userId;
      const activity = await activityService.getById(activityId, viewerId);
      res.json(activity);
    } catch (err) { next(err); }
  }

  /** UC14: Create activity (Organiser) */
  async create(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const files = (req.files as Express.Multer.File[]) || [];
      const imageUrls = files.map(f => `/uploads/${f.filename}`);
      const imageFileNames = files.map(f => f.originalname);

      const activity = await activityService.create(req.user!.userId, {
        ...req.body,
        latitude: parseFloat(req.body.latitude),
        longitude: parseFloat(req.body.longitude),
        startTime: new Date(req.body.startTime),
        endTime: new Date(req.body.endTime),
        imageUrls,
        imageFileNames,
      });
      res.status(201).json(activity);
    } catch (err) { next(err); }
  }

  /** UC15: Update activity */
  async update(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.id);
      const data = { ...req.body };
      if (data.latitude) data.latitude = parseFloat(data.latitude);
      if (data.longitude) data.longitude = parseFloat(data.longitude);
      if (data.startTime) data.startTime = new Date(data.startTime);
      if (data.endTime) data.endTime = new Date(data.endTime);

      const updated = await activityService.update(activityId, req.user!.userId, data, req.user!.role === 'ADMIN');

      // Notify interested users of major update
      const interests = await prisma.interest.findMany({
        where: { activityId, isActive: true, participantId: { not: req.user!.userId } },
        select: { participantId: true },
      });
      for (const i of interests) {
        const notif = await notificationService.create({
          recipientId: i.participantId,
          type: 'ACTIVITY_UPDATE',
          title: 'Activity Updated',
          description: `"${updated.title}" has been updated.`,
          relatedActivityId: activityId,
        });
        emitNotification(io, i.participantId, notif);
      }

      res.json(updated);
    } catch (err) { next(err); }
  }

  /** UC16: Delete activity */
  async delete(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.id);

      // Get activity title + interested users before deletion
      const activity = await prisma.activity.findUnique({
        where: { id: activityId },
        include: { interests: { where: { isActive: true }, select: { participantId: true } } },
      });

      await activityService.delete(activityId, req.user!.userId, req.user!.role === 'ADMIN');

      // Notify interested users
      if (activity) {
        for (const i of activity.interests) {
          const notif = await notificationService.notifyActivityCancelled(
            i.participantId, activity.title, activityId
          );
          emitNotification(io, i.participantId, notif);
        }
      }

      res.json({ message: 'Activity deleted successfully' });
    } catch (err) { next(err); }
  }

  /** Get organiser's own activities */
  async getMyActivities(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activities = await activityService.getByOrganiser(req.user!.userId);
      res.json(activities);
    } catch (err) { next(err); }
  }

  /** Get activities the current user has expressed interest in */
  async getMyInterests(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activities = await activityService.getMyInterests(req.user!.userId);
      res.json(activities);
    } catch (err) { next(err); }
  }

  /** Add images to an existing activity */
  async addImages(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.id);
      const files = (req.files as Express.Multer.File[]) || [];
      if (files.length === 0) { res.status(400).json({ message: 'No files uploaded' }); return; }

      const images = await Promise.all(files.map(f =>
        prisma.activityImage.create({
          data: { activityId, imageUrl: `/uploads/${f.filename}`, fileName: f.originalname },
        })
      ));
      res.status(201).json(images);
    } catch (err) { next(err); }
  }

  /** Delete a single image from an activity */
  async deleteImage(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const imageId = parseInt(req.params.imageId);
      const image = await prisma.activityImage.findUnique({ where: { id: imageId } });
      if (!image) { res.status(404).json({ message: 'Image not found' }); return; }
      await prisma.activityImage.delete({ where: { id: imageId } });
      res.json({ message: 'Image deleted' });
    } catch (err) { next(err); }
  }
}

export const activityController = new ActivityController();
