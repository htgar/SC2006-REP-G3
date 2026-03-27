/**
 * Analytics Routes - UC17
 */
import { Router } from 'express';
import { analyticsController } from '../controllers';
import { requireUserRole } from '../controllers/accesscontrol.controller';

const router = Router();

router.get('/summary', requireUserRole, (req, res, next) =>
  analyticsController.getOrganiserSummary(req, res, next)
);
router.get('/:activityId', requireUserRole, (req, res, next) =>
  analyticsController.getActivityAnalytics(req, res, next)
);

export default router;
