/**
 * Activity Routes - UC04-06, UC14-16
 */
import { Router } from 'express';
import { activityController } from '../controllers';
import { authMiddleware } from '../middleware';
import { requireUserRole, requireActivityOwnership } from '../controllers/accesscontrol.controller';
import { upload } from '../middleware/upload';

const router = Router();

// Public routes
router.get('/', (req, res, next) => activityController.browse(req, res, next));
router.get('/:id', (req, res, next) => activityController.getById(req, res, next));

// Authenticated user routes
router.post('/',
  authMiddleware,
  requireUserRole,
  upload.array('images', 4),
  (req, res, next) => activityController.create(req, res, next)
);

router.get('/mine',
  authMiddleware,
  (req, res, next) => activityController.getMyActivities(req, res, next)
);

router.get('/organiser/mine',
  authMiddleware,
  (req, res, next) => activityController.getMyActivities(req, res, next)
);

router.get('/participant/interests',
  authMiddleware,
  (req, res, next) => activityController.getMyInterests(req, res, next)
);

router.patch('/:id',
  authMiddleware,
  requireUserRole,
  requireActivityOwnership,
  (req, res, next) => activityController.update(req, res, next)
);

router.delete('/:id',
  authMiddleware,
  requireUserRole,
  requireActivityOwnership,
  (req, res, next) => activityController.delete(req, res, next)
);

router.post('/:id/images',
  authMiddleware,
  requireUserRole,
  requireActivityOwnership,
  upload.array('images', 4),
  (req, res, next) => activityController.addImages(req, res, next)
);

router.delete('/:id/images/:imageId',
  authMiddleware,
  requireUserRole,
  requireActivityOwnership,
  (req, res, next) => activityController.deleteImage(req, res, next)
);

export default router;
