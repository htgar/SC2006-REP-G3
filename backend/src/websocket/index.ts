/**
 * GoJio Platform - WebSocket Handler
 * FR 5.1.3: Deliver messages within 2 seconds
 * FR 5.2.5: Real-time notification updates
 */
import { Server, Socket } from 'socket.io';
import jwt from 'jsonwebtoken';
import { config } from '../config';
import { messageService } from '../services/message.service';
import { notificationService } from '../services/notification.service';

interface AuthenticatedSocket extends Socket {
  userId?: number;
  userRole?: string;
}

export function initializeWebSocket(io: Server): void {
  // JWT authentication for socket connections
  io.use(async (socket: AuthenticatedSocket, next) => {
    try {
      const token = socket.handshake.auth?.token || socket.handshake.headers?.authorization?.split(' ')[1];
      if (!token) return next(new Error('Authentication required'));

      const payload = jwt.verify(token, config.jwtSecret) as any;
      socket.userId = payload.userId;
      socket.userRole = payload.role;
      next();
    } catch {
      next(new Error('Invalid or expired token'));
    }
  });

  io.on('connection', (socket: AuthenticatedSocket) => {
    const userId = socket.userId!;
    console.log(`[WS] User ${userId} connected (${socket.id})`);

    // Join user's personal notification room
    socket.join(`user:${userId}`);

    // Join conversation room
    socket.on('join:conversation', async (connectionId: number) => {
      try {
        await messageService.assertMembership(connectionId, userId);
        socket.join(`conversation:${connectionId}`);
        socket.emit('joined:conversation', { connectionId });
      } catch {
        socket.emit('error', { message: 'Cannot join this conversation' });
      }
    });

    // Leave conversation room
    socket.on('leave:conversation', (connectionId: number) => {
      socket.leave(`conversation:${connectionId}`);
    });

    // Send message via WebSocket (alternative to REST)
    socket.on('message:send', async (data: { connectionId: number; content: string }) => {
      try {
        const message = await messageService.sendMessage(data.connectionId, userId, data.content);

        // Emit to all room members
        io.to(`conversation:${data.connectionId}`).emit('message:new', {
          messageId: message.id,
          connectionId: data.connectionId,
          senderId: message.senderId,
          senderName: message.sender?.name,
          senderPlanningArea: message.sender?.planningArea,
          content: message.content,
          sentAt: message.sentAt,
          messageType: message.messageType,
        });

        // Confirm delivery to sender
        socket.emit('message:sent', { tempId: data.connectionId, messageId: message.id });
      } catch (err: any) {
        socket.emit('error', { message: err.message || 'Failed to send message' });
      }
    });

    // Mark messages as read
    socket.on('message:read', async (data: { connectionId: number }) => {
      try {
        await messageService.markAsRead(data.connectionId, userId);
        // Notify sender of read receipt
        socket.to(`conversation:${data.connectionId}`).emit('message:read', {
          connectionId: data.connectionId,
          readBy: userId,
          readAt: new Date(),
        });
        // Update badge
        const badges = await notificationService.getBadgeCounts(userId);
        socket.emit('badge:update', badges);
      } catch { /* ignore */ }
    });

    // Typing indicators
    socket.on('typing:start', (connectionId: number) => {
      socket.to(`conversation:${connectionId}`).emit('typing:start', { userId, connectionId });
    });
    socket.on('typing:stop', (connectionId: number) => {
      socket.to(`conversation:${connectionId}`).emit('typing:stop', { userId, connectionId });
    });

    // Request badge counts on connect
    socket.on('badges:get', async () => {
      try {
        const badges = await notificationService.getBadgeCounts(userId);
        socket.emit('badge:update', badges);
      } catch { /* ignore */ }
    });

    socket.on('disconnect', (reason) => {
      console.log(`[WS] User ${userId} disconnected: ${reason}`);
    });

    socket.on('error', (err) => {
      console.error(`[WS] Socket error for user ${userId}:`, err);
    });
  });
}

/** Emit a notification to a specific user */
export function emitNotification(io: Server, userId: number, notification: any): void {
  io.to(`user:${userId}`).emit('notification:new', notification);
}

/** Emit a new message to a conversation room */
export function emitMessage(io: Server, connectionId: number, message: {
  messageId: number; senderId: number; content: string; sentAt: Date;
}): void {
  io.to(`conversation:${connectionId}`).emit('message:new', { ...message, connectionId });
}

/** Emit badge update to a user (FR 5.2.1, 5.2.2) */
export function emitBadgeUpdate(io: Server, userId: number, badges: {
  messages: number; requests: number; notifications: number;
}): void {
  io.to(`user:${userId}`).emit('badge:update', badges);
}

/** Emit a connection request notification */
export function emitConnectionRequest(io: Server, receiverId: number, request: {
  requestId: number; senderPlanningArea: string; activityTitle: string; personalMessage?: string;
}): void {
  io.to(`user:${receiverId}`).emit('connection:request', request);
}

/** Emit connection response to requester */
export function emitConnectionResponse(io: Server, senderId: number, response: {
  requestId: number; status: 'ACCEPTED' | 'DECLINED'; connectionId?: number;
}): void {
  io.to(`user:${senderId}`).emit('connection:response', response);
}
