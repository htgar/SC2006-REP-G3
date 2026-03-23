/**
 * User Routes - UC03: Update Profile
 */
import { Router } from 'express';
import { z } from 'zod';
import { userController } from '../controllers';
import { validateBody } from '../middleware';

const router = Router();

const updateProfileSchema = z.object({
  name: z.string().min(1).max(100).optional(),
  planningArea: z.string().optional(),
  interestPreferences: z.array(z.string()).optional(),
  role: z.enum(['PARTICIPANT', 'ORGANISER']).optional(),
  organisationName: z.string().optional(),
});

const updatePrivacySchema = z.object({
  profileVisibility: z.enum(['PUBLIC', 'NEIGHBOURS_ONLY', 'PRIVATE']).optional(),
  messagePermission: z.enum(['EVERYONE', 'CONNECTIONS_ONLY', 'NOBODY']).optional(),
  locationSharingEnabled: z.boolean().optional(),
});

router.get('/me', (req, res, next) => userController.getCurrentUser(req, res, next));
router.patch('/me/profile', validateBody(updateProfileSchema), (req, res, next) =>
  userController.updateProfile(req, res, next)
);
router.patch('/me/privacy', validateBody(updatePrivacySchema), (req, res, next) =>
  userController.updatePrivacy(req, res, next)
);

export default router;
