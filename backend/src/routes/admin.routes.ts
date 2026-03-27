import { Router } from 'express';
import { z } from 'zod';
import { adminController } from '../controllers/admin.controller';
import { validateBody } from '../middleware';

const router = Router();

const updateEventStatusSchema = z.object({
  status: z.enum(['DRAFT', 'PUBLISHED', 'CANCELLED', 'COMPLETED']),
});

router.get('/events', (req, res, next) => adminController.listEvents(req, res, next));
router.delete('/events/:activityId', (req, res, next) => adminController.deleteEvent(req, res, next));
router.patch('/events/:activityId/status', validateBody(updateEventStatusSchema), (req, res, next) =>
  adminController.updateEventStatus(req, res, next)
);

export default router;
