/**
 * GoJio Platform - Backend Entry Point
 */
import express from 'express';
import cors from 'cors';
import { createServer } from 'http';
import { Server } from 'socket.io';
import dotenv from 'dotenv';
import path from 'path';

dotenv.config();

import { config } from './config';
import { errorHandler } from './middleware/errorHandler';
import { authMiddleware } from './middleware/auth';
import { requireAdminRole } from './controllers/accesscontrol.controller';

import authRoutes from './routes/auth.routes';
import userRoutes from './routes/user.routes';
import activityRoutes from './routes/activity.routes';
import connectionRoutes from './routes/connection.routes';
import messageRoutes from './routes/message.routes';
import notificationRoutes from './routes/notification.routes';
import analyticsRoutes from './routes/analytics.routes';
import mapLayersRoutes from './routes/mapLayers.routes';
import adminRoutes from './routes/admin.routes';

import { initializeWebSocket } from './websocket';
import { scheduleDailySync } from './services/datasync.service';
import prisma from './utils/prisma';

const app = express();
const httpServer = createServer(app);

export const io = new Server(httpServer, {
  cors: {
    origin: config.frontendUrl,
    methods: ['GET', 'POST'],
    credentials: true,
  },
});

// ── Middleware ──────────────────────────────────────────────
app.use(cors({ origin: config.frontendUrl, credentials: true }));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Serve uploaded images statically
app.use('/uploads', express.static(path.resolve(config.uploadDir)));

// Simple request logger
app.use((req, _res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

// ── Health check ────────────────────────────────────────────
app.get('/health', (_req, res) => res.json({ status: 'ok', timestamp: new Date() }));

// ── Sync status (public) ─────────────────────────────────────
app.get('/api/sync/status', async (_req, res) => {
  try {
    const sources = await (await import('./utils/prisma')).default.dataSource.findMany({
      select: { name: true, lastSyncAt: true },
      orderBy: { name: 'asc' },
    });
    const staleThreshold = new Date(Date.now() - 23 * 60 * 60 * 1000);
    const result = sources.map((s: any) => ({
      name: s.name,
      lastSyncAt: s.lastSyncAt,
      isStale: !s.lastSyncAt || s.lastSyncAt < staleThreshold,
    }));
    res.json({ sources: result, checkedAt: new Date() });
  } catch (e) {
    res.status(500).json({ error: 'Failed to fetch sync status' });
  }
});

// ── Public routes ───────────────────────────────────────────
app.use('/api/auth', authRoutes);
app.use('/api/activities', activityRoutes); // GET routes are public, write routes protected
app.use('/api/map-layers', mapLayersRoutes); // public geospatial overlays

// ── Protected routes ────────────────────────────────────────
app.use('/api/users', authMiddleware, userRoutes);
app.use('/api/connections', authMiddleware, connectionRoutes);
app.use('/api/messages', authMiddleware, messageRoutes);
app.use('/api/notifications', authMiddleware, notificationRoutes);
app.use('/api/analytics', authMiddleware, analyticsRoutes);
app.use('/api/admin', authMiddleware, requireAdminRole, adminRoutes);

// Admin: manual sync trigger
import { dataSyncController } from './controllers/datasync.controller';
app.post('/api/admin/sync', authMiddleware, requireAdminRole, (req, res, next) =>
  dataSyncController.triggerSync(req, res, next)
);
app.get('/api/admin/sync/logs', authMiddleware, requireAdminRole, (req, res, next) =>
  dataSyncController.getSyncLogs(req, res, next)
);

// ── Error handling ──────────────────────────────────────────
app.use(errorHandler);

// ── WebSocket ───────────────────────────────────────────────
initializeWebSocket(io);

// ── Server startup ──────────────────────────────────────────
const PORT = config.port || 3001;
const DB_CONNECT_MAX_ATTEMPTS = parseInt(process.env.DB_CONNECT_MAX_ATTEMPTS || '30', 10);
const DB_CONNECT_RETRY_DELAY_MS = parseInt(process.env.DB_CONNECT_RETRY_DELAY_MS || '2000', 10);

async function connectToDatabaseWithRetry() {
  for (let attempt = 1; attempt <= DB_CONNECT_MAX_ATTEMPTS; attempt += 1) {
    try {
      await prisma.$connect();
      console.log(`[DB] PostgreSQL connected (attempt ${attempt}/${DB_CONNECT_MAX_ATTEMPTS})`);
      return;
    } catch (err) {
      if (attempt === DB_CONNECT_MAX_ATTEMPTS) {
        console.error('[DB] Failed to connect to database:', err);
        process.exit(1);
      }
      console.warn(`[DB] Connection attempt ${attempt}/${DB_CONNECT_MAX_ATTEMPTS} failed. Retrying in ${DB_CONNECT_RETRY_DELAY_MS}ms...`);
      await new Promise((resolve) => setTimeout(resolve, DB_CONNECT_RETRY_DELAY_MS));
    }
  }
}

async function main() {
  await connectToDatabaseWithRetry();

  httpServer.listen(PORT, () => {
    console.log(`[Server] GoJio Backend running on port ${PORT} (${config.nodeEnv})`);
    console.log(`[Server] Frontend URL: ${config.frontendUrl}`);
  });

  // Start daily data sync scheduler (FR 7.2.1)
  if (config.nodeEnv !== 'test') {
    scheduleDailySync();
  }
}

// Graceful shutdown
process.on('SIGTERM', async () => {
  console.log('[Server] SIGTERM received, shutting down...');
  await prisma.$disconnect();
  process.exit(0);
});

main().catch((err) => {
  console.error('[Server] Fatal error:', err);
  process.exit(1);
});

export { app };
