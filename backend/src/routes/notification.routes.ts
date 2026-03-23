/**
 * Notification Routes - UC13
 */
import { Router } from 'express';
import { notificationController } from '../controllers';

const router = Router();

router.get('/', (req, res, next) => notificationController.getNotifications(req, res, next));
router.get('/badges', (req, res, next) => notificationController.getBadgeCounts(req, res, next));
router.post('/read-all', (req, res, next) => notificationController.markAllAsRead(req, res, next));
router.post('/:id/read', (req, res, next) => notificationController.markAsRead(req, res, next));

export default router;
