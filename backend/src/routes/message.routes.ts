/**
 * Message Routes - UC11-12
 */
import { Router } from 'express';
import { z } from 'zod';
import { messageController } from '../controllers';
import { validateBody } from '../middleware';

const router = Router();

const sendMessageSchema = z.object({
  content: z.string().min(1, 'Message cannot be empty').max(2000),
});

router.get('/conversations', (req, res, next) =>
  messageController.getConversations(req, res, next)
);
router.get('/unread', (req, res, next) =>
  messageController.getUnreadCount(req, res, next)
);
router.get('/:connectionId', (req, res, next) =>
  messageController.getMessages(req, res, next)
);
router.post('/:connectionId', validateBody(sendMessageSchema), (req, res, next) =>
  messageController.sendMessage(req, res, next)
);
router.post('/:connectionId/read', (req, res, next) =>
  messageController.markAsRead(req, res, next)
);

export default router;
