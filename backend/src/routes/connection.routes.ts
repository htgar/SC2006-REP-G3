/**
 * Connection Routes - UC07-10
 */
import { Router } from 'express';
import { z } from 'zod';
import { connectionController } from '../controllers';
import { validateBody } from '../middleware';

const router = Router();

const sendRequestSchema = z.object({
  receiverId: z.union([z.number(), z.string()]),
  activityId: z.union([z.number(), z.string()]),
  personalMessage: z.string().max(500).optional(),
});

const broadcastSchema = z.object({
  activityId: z.union([z.number(), z.string()]),
  personalMessage: z.string().max(500).optional(),
});

// Interest
router.post('/interests/:activityId', (req, res, next) =>
  connectionController.expressInterest(req, res, next)
);
router.delete('/interests/:activityId', (req, res, next) =>
  connectionController.withdrawInterest(req, res, next)
);
router.get('/interests/:activityId/status', (req, res, next) =>
  connectionController.checkInterest(req, res, next)
);

// Neighbour discovery
router.get('/neighbours/:activityId', (req, res, next) =>
  connectionController.findNeighbours(req, res, next)
);

// Organiser: participants + direct chat
router.get('/participants/:activityId', (req, res, next) =>
  connectionController.getActivityParticipants(req, res, next)
);
router.post('/direct', (req, res, next) =>
  connectionController.startDirectChat(req, res, next)
);

// Connection requests
router.post('/requests', validateBody(sendRequestSchema), (req, res, next) =>
  connectionController.sendRequest(req, res, next)
);
router.post('/requests/broadcast', validateBody(broadcastSchema), (req, res, next) =>
  connectionController.broadcastRequest(req, res, next)
);
router.get('/requests/pending', (req, res, next) =>
  connectionController.getPendingRequests(req, res, next)
);
router.post('/requests/:requestId/accept', (req, res, next) =>
  connectionController.acceptRequest(req, res, next)
);
router.post('/requests/:requestId/decline', (req, res, next) =>
  connectionController.declineRequest(req, res, next)
);
router.delete('/requests/:requestId', (req, res, next) =>
  connectionController.cancelRequest(req, res, next)
);

// Connections list
router.get('/', (req, res, next) => connectionController.getConnections(req, res, next));

export default router;
