/**
 * GoJio Platform - Connection Controller
 * UC07-10: Interest, Neighbours, Requests, Accept/Decline
 */
import { Request, Response, NextFunction } from 'express';
import { connectionService } from '../services/connection.service';
import { notificationService } from '../services/notification.service';
import { io } from '../index';
import { emitNotification, emitConnectionRequest, emitConnectionResponse, emitBadgeUpdate } from '../websocket';
import prisma from '../utils/prisma';

export class ConnectionController {
  /** UC07: Express interest */
  async expressInterest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.activityId);
      const userId = req.user!.userId;
      const interest = await connectionService.expressInterest(userId, activityId);

      // Notify other interested users in same area (FR 5.2.3)
      const user = await prisma.user.findUnique({ where: { id: userId }, select: { planningArea: true } });
      const activity = await prisma.activity.findUnique({ where: { id: activityId }, select: { title: true } });

      if (user && activity) {
        const otherInterested = await prisma.interest.findMany({
          where: { activityId, isActive: true, participantId: { not: userId },
                   participant: { planningArea: user.planningArea } },
          select: { participantId: true },
        });
        for (const other of otherInterested) {
          const notif = await notificationService.notifyInterestMatch(
            other.participantId, activity.title, activityId
          );
          emitNotification(io, other.participantId, notif);
        }
      }

      res.json(interest);
    } catch (err) { next(err); }
  }

  /** UC07: Withdraw interest */
  async withdrawInterest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      await connectionService.withdrawInterest(req.user!.userId, parseInt(req.params.activityId));
      res.json({ message: 'Interest withdrawn' });
    } catch (err) { next(err); }
  }

  /** Check interest status */
  async checkInterest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const isInterested = await connectionService.isInterested(
        req.user!.userId, parseInt(req.params.activityId)
      );
      res.json({ isInterested });
    } catch (err) { next(err); }
  }

  /** UC08: Find interested neighbours */
  async findNeighbours(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.activityId);
      const radiusKm = req.query.radiusKm ? parseFloat(req.query.radiusKm as string) : undefined;
      const neighbours = await connectionService.findNeighbours(req.user!.userId, activityId, radiusKm);
      res.json(neighbours);
    } catch (err) { next(err); }
  }

  /** Organiser: get participants with real names */
  async getActivityParticipants(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activityId = parseInt(req.params.activityId);
      const participants = await connectionService.getActivityParticipants(req.user!.userId, activityId);
      res.json(participants);
    } catch (err) { next(err); }
  }

  /** Organiser: start direct private chat with a participant */
  async startDirectChat(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { participantId, activityId } = req.body;
      const result = await connectionService.startDirectChat(
        req.user!.userId, parseInt(participantId), parseInt(activityId)
      );
      res.json(result);
    } catch (err) { next(err); }
  }

  /** UC09: Send connection request */
  async sendRequest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { receiverId, activityId, personalMessage } = req.body;
      const request = await connectionService.sendRequest(
        req.user!.userId, parseInt(receiverId), parseInt(activityId), personalMessage
      );

      // Notify receiver (FR 4.3.3: within 30 seconds)
      const activity = await prisma.activity.findUnique({
        where: { id: parseInt(activityId) }, select: { title: true }
      });
      const sender = await prisma.user.findUnique({
        where: { id: req.user!.userId }, select: { planningArea: true }
      });

      if (activity && sender) {
        const notif = await notificationService.notifyConnectionRequest(
          parseInt(receiverId), sender.planningArea, activity.title, request.id, parseInt(activityId)
        );
        emitNotification(io, parseInt(receiverId), notif);
        emitConnectionRequest(io, parseInt(receiverId), {
          requestId: request.id,
          senderPlanningArea: sender.planningArea,
          activityTitle: activity.title,
          personalMessage,
        });

        // Update badges
        const badges = await notificationService.getBadgeCounts(parseInt(receiverId));
        emitBadgeUpdate(io, parseInt(receiverId), badges);
      }

      res.status(201).json(request);
    } catch (err) { next(err); }
  }

  /** UC09: Broadcast request to all neighbours */
  async broadcastRequest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { activityId, personalMessage } = req.body;
      const requests = await connectionService.broadcastRequest(
        req.user!.userId, parseInt(activityId), personalMessage
      );

      const activity = await prisma.activity.findUnique({
        where: { id: parseInt(activityId) }, select: { title: true }
      });
      const sender = await prisma.user.findUnique({
        where: { id: req.user!.userId }, select: { planningArea: true }
      });

      if (activity && sender) {
        for (const req2 of requests) {
          const notif = await notificationService.notifyConnectionRequest(
            req2.receiverId, sender.planningArea, activity.title, req2.id, parseInt(activityId)
          );
          emitNotification(io, req2.receiverId, notif);
          const badges = await notificationService.getBadgeCounts(req2.receiverId);
          emitBadgeUpdate(io, req2.receiverId, badges);
        }
      }

      res.status(201).json({ sent: requests.length, requests });
    } catch (err) { next(err); }
  }

  /** UC10: Accept connection request */
  async acceptRequest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const requestId = parseInt(req.params.requestId);
      const result = await connectionService.acceptRequest(requestId, req.user!.userId);

      const activity = await prisma.activity.findUnique({
        where: { id: result.request.activityId }, select: { title: true }
      });
      if (activity) {
        const notif = await notificationService.notifyRequestAccepted(
          result.request.senderId, activity.title,
          requestId, result.connection.id, result.request.activityId
        );
        emitNotification(io, result.request.senderId, notif);
        emitConnectionResponse(io, result.request.senderId, {
          requestId,
          status: 'ACCEPTED',
          connectionId: result.connection.id,
        });
        const badges = await notificationService.getBadgeCounts(result.request.senderId);
        emitBadgeUpdate(io, result.request.senderId, badges);
      }

      res.json(result);
    } catch (err) { next(err); }
  }

  /** UC10: Decline connection request */
  async declineRequest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const requestId = parseInt(req.params.requestId);
      const request = await connectionService.declineRequest(requestId, req.user!.userId);

      const activity = await prisma.activity.findUnique({
        where: { id: request.activityId }, select: { title: true }
      });
      if (activity) {
        const notif = await notificationService.notifyRequestDeclined(
          request.senderId, activity.title, requestId, request.activityId
        );
        emitNotification(io, request.senderId, notif);
        emitConnectionResponse(io, request.senderId, { requestId, status: 'DECLINED' });
      }

      res.json(request);
    } catch (err) { next(err); }
  }

  /** Cancel a sent connection request (sender only, while PENDING) */
  async cancelRequest(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const requestId = parseInt(req.params.requestId);
      const request = await connectionService.cancelRequest(requestId, req.user!.userId);
      res.json(request);
    } catch (err) { next(err); }
  }

  /** Get pending requests for current user */
  async getPendingRequests(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const requests = await connectionService.getPendingRequests(req.user!.userId);
      res.json(requests);
    } catch (err) { next(err); }
  }

  /** Get all connections for current user */
  async getConnections(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const connections = await connectionService.getUserConnections(req.user!.userId);
      res.json(connections);
    } catch (err) { next(err); }
  }
}

export const connectionController = new ConnectionController();
