/**
 * Analytics Routes - UC17
 */
import { Router } from 'express';
import { analyticsController } from '../controllers';
import { requireOrganiserRole } from '../controllers/accesscontrol.controller';

const router = Router();

router.get('/summary', requireOrganiserRole, (req, res, next) =>
  analyticsController.getOrganiserSummary(req, res, next)
);
router.get('/:activityId', requireOrganiserRole, (req, res, next) =>
  analyticsController.getActivityAnalytics(req, res, next)
);

export default router;
