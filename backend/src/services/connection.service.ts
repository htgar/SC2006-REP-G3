/**
 * GoJio Platform - Connection Service
 * UC07: Express Interest, UC08: Find Neighbours, UC09: Send Request, UC10: Accept/Decline
 */
import prisma from '../utils/prisma';
import { RequestStatus, ConnectionType, MessageType } from '../types/prisma-enums';
import { NotFoundError, ConflictError, ValidationError, AuthorizationError } from '../middleware/errorHandler';

export class ConnectionService {
  constructor(private prisma: any) {}

  /**
   * UC07: Express Interest in an activity
   * Also adds the user to the activity's group connection, creating it if needed.
   */
  async expressInterest(participantId: number, activityId: number): Promise<any> {
    const activity = await this.prisma.activity.findUnique({ where: { id: activityId } });
    if (!activity) throw new NotFoundError('Activity');

    const existing = await this.prisma.interest.findUnique({
      where: { participantId_activityId: { participantId, activityId } },
    });

    let interest;
    if (existing) {
      // Update if inactive, or keep as-is — but always fall through to group logic below
      interest = existing.isActive
        ? existing
        : await this.prisma.interest.update({
            where: { id: existing.id },
            data: { isActive: true },
          });
    } else {
      interest = await this.prisma.interest.create({
        data: { participantId, activityId, isActive: true },
      });
    }

    // Always ensure user is in the group connection (idempotent)
    await this.ensureGroupMembership(participantId, activityId, activity);

    return interest;
  }

  private async ensureGroupMembership(participantId: number, activityId: number, activity: any): Promise<void> {
    let groupConnection = await this.prisma.connection.findFirst({
      where: { activityId, connectionType: ConnectionType.GROUP, status: 'ACTIVE' },
      include: { members: { select: { participantId: true } } },
    });

    if (!groupConnection) {
      groupConnection = await this.prisma.connection.create({
        data: {
          activityId,
          connectionType: ConnectionType.GROUP,
          members: { create: [{ participantId: activity.organiserId }] },
        },
        include: { members: { select: { participantId: true } } },
      });
    }

    const memberIds = new Set(groupConnection.members.map((m: any) => m.participantId));

    if (!memberIds.has(participantId)) {
      await this.prisma.connectionMember.create({
        data: { connectionId: groupConnection.id, participantId },
      });

      const existingMembers = await this.prisma.connectionMember.findMany({
        where: { connectionId: groupConnection.id, isActive: true, participantId: { not: participantId } },
      });
      await this.prisma.message.create({
        data: {
          connectionId: groupConnection.id,
          senderId: participantId,
          content: 'joined the group',
          messageType: MessageType.SYSTEM,
          deliveredAt: new Date(),
          receipts: { create: existingMembers.map((m: any) => ({ recipientId: m.participantId })) },
        },
      });
    }
  }

  /**
   * UC07: Withdraw Interest
   * Also removes the user from the activity's group connection.
   */
  async withdrawInterest(participantId: number, activityId: number): Promise<void> {
    const interest = await this.prisma.interest.findUnique({
      where: { participantId_activityId: { participantId, activityId } },
    });
    if (!interest) throw new NotFoundError('Interest');

    await this.prisma.interest.update({
      where: { id: interest.id },
      data: { isActive: false },
    });

    // Remove from group connection
    const groupConnection = await this.prisma.connection.findFirst({
      where: { activityId, connectionType: ConnectionType.GROUP, status: 'ACTIVE' },
    });
    if (groupConnection) {
      await this.prisma.connectionMember.updateMany({
        where: { connectionId: groupConnection.id, participantId },
        data: { isActive: false, leftAt: new Date() },
      });
    }
  }

  /**
   * Check if user is interested in activity
   */
  async isInterested(participantId: number, activityId: number): Promise<boolean> {
    const interest = await this.prisma.interest.findUnique({
      where: { participantId_activityId: { participantId, activityId } },
    });
    return !!(interest?.isActive);
  }

  /**
   * UC08: Find interested neighbours for an activity
   * FR 4.2.3: Respect privacy settings
   */
  async findNeighbours(
    participantId: number,
    activityId: number,
    _radiusKm?: number
  ): Promise<any[]> {
    const currentUser = await this.prisma.user.findUnique({ where: { id: participantId } });
    if (!currentUser) throw new NotFoundError('User');

    const interests = await this.prisma.interest.findMany({
      where: {
        activityId,
        isActive: true,
        participantId: { not: participantId },
        participant: { locationSharingEnabled: true },
      },
      include: {
        participant: {
          select: {
            id: true,
            planningArea: true,
            interestPreferences: true,
            locationSharingEnabled: true,
            latitude: true,
            longitude: true,
          },
        },
      },
    });

    // Check existing connections/requests to avoid duplicate
    const sentRequests = await this.prisma.connectionRequest.findMany({
      where: { senderId: participantId, activityId, status: { in: ['PENDING', 'ACCEPTED'] } },
      select: { receiverId: true },
    });
    const receivedRequests = await this.prisma.connectionRequest.findMany({
      where: { receiverId: participantId, activityId, status: { in: ['PENDING', 'ACCEPTED'] } },
      select: { senderId: true },
    });
    const existingPartnerIds = new Set([
      ...sentRequests.map((r: any) => r.receiverId),
      ...receivedRequests.map((r: any) => r.senderId),
    ]);

    return interests
      .filter((i: any) => !existingPartnerIds.has(i.participantId))
      .map((i: any) => ({
        planningArea: i.participant.planningArea,
        commonInterests: i.participant.interestPreferences?.filter((p: string) =>
          currentUser.interestPreferences?.includes(p as any)
        ).length ?? 0,
        interestedSince: i.createdAt,
        participantId: i.participantId,
      }));
  }

  /**
   * UC09: Send connection request
   */
  async sendRequest(
    senderId: number,
    receiverId: number,
    activityId: number,
    personalMessage?: string
  ): Promise<any> {
    if (senderId === receiverId) {
      throw new ValidationError('You cannot send a connection request to yourself');
    }

    const existing = await this.prisma.connectionRequest.findFirst({
      where: {
        senderId,
        receiverId,
        activityId,
        status: RequestStatus.PENDING,
      },
    });
    if (existing) throw new ConflictError('Connection request already pending');

    const alreadyConnected = await this.prisma.connectionRequest.findFirst({
      where: {
        OR: [
          { senderId, receiverId, activityId },
          { senderId: receiverId, receiverId: senderId, activityId },
        ],
        status: RequestStatus.ACCEPTED,
      },
    });
    if (alreadyConnected) throw new ConflictError('Already connected with this user for this activity');

    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // 7 days

    return this.prisma.connectionRequest.create({
      data: {
        senderId,
        receiverId,
        activityId,
        personalMessage,
        status: RequestStatus.PENDING,
        expiresAt,
      },
      include: {
        sender: { select: { id: true, planningArea: true } },
        activity: { select: { id: true, title: true } },
      },
    });
  }

  /**
   * Broadcast request to all interested neighbours
   */
  async broadcastRequest(senderId: number, activityId: number, personalMessage?: string): Promise<any[]> {
    const neighbours = await this.findNeighbours(senderId, activityId);
    const results = await Promise.allSettled(
      neighbours.map((n) =>
        this.sendRequest(senderId, n.participantId, activityId, personalMessage)
      )
    );
    return results
      .filter((r) => r.status === 'fulfilled')
      .map((r: any) => (r as PromiseFulfilledResult<any>).value);
  }

  /**
   * UC10: Accept connection request
   */
  async acceptRequest(requestId: number, receiverId: number): Promise<any> {
    const request = await this.prisma.connectionRequest.findUnique({
      where: { id: requestId },
    });
    if (!request) throw new NotFoundError('Connection request');
    if (request.receiverId !== receiverId) throw new AuthorizationError();
    if (request.status !== RequestStatus.PENDING) {
      throw new ValidationError('This request has already been processed');
    }

    // Update request + create connection
    const [updatedRequest, connection] = await this.prisma.$transaction([
      this.prisma.connectionRequest.update({
        where: { id: requestId },
        data: { status: RequestStatus.ACCEPTED, respondedAt: new Date() },
      }),
      this.prisma.connection.create({
        data: {
          activityId: request.activityId,
          createdFromRequestId: requestId,
          connectionType: ConnectionType.PRIVATE,
          members: {
            create: [
              { participantId: request.senderId },
              { participantId: request.receiverId },
            ],
          },
        },
        include: { members: true },
      }),
    ]);

    return { request: updatedRequest, connection };
  }

  /**
   * UC10: Decline connection request
   */
  async declineRequest(requestId: number, receiverId: number): Promise<any> {
    const request = await this.prisma.connectionRequest.findUnique({ where: { id: requestId } });
    if (!request) throw new NotFoundError('Connection request');
    if (request.receiverId !== receiverId) throw new AuthorizationError();
    if (request.status !== RequestStatus.PENDING) {
      throw new ValidationError('This request has already been processed');
    }

    return this.prisma.connectionRequest.update({
      where: { id: requestId },
      data: { status: RequestStatus.DECLINED, respondedAt: new Date() },
    });
  }

  /**
   * Get pending connection requests for a user
   */
  async getPendingRequests(userId: number): Promise<any[]> {
    return this.prisma.connectionRequest.findMany({
      where: { receiverId: userId, status: RequestStatus.PENDING },
      include: {
        sender: { select: { id: true, planningArea: true } },
        activity: { select: { id: true, title: true, category: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  /**
   * Get user's connections
   */
  async getUserConnections(userId: number): Promise<any[]> {
    return this.prisma.connection.findMany({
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
        },
      },
    });
  }
}

export const connectionService = new ConnectionService(prisma);
