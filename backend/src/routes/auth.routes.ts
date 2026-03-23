/**
 * Auth Routes - UC01: Register, UC02: Login/Logout
 */
import { Router } from 'express';
import { z } from 'zod';
import { userController } from '../controllers';
import { validateBody, authMiddleware } from '../middleware';

const router = Router();

const registerSchema = z.object({
  email: z.string().email('Invalid email format'),
  password: z.string().min(8, 'Password must be at least 8 characters'),
  name: z.string().min(1, 'Name is required').max(100),
  role: z.enum(['PARTICIPANT', 'ORGANISER']).default('PARTICIPANT'),
  planningArea: z.string().min(1, 'Planning area is required'),
  interestPreferences: z.array(z.string()).optional(),
  locationSharingEnabled: z.boolean().optional(),
  organisationName: z.string().optional(),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1, 'Password is required'),
});

router.post('/register', validateBody(registerSchema), (req, res, next) =>
  userController.register(req, res, next)
);

router.post('/login', validateBody(loginSchema), (req, res, next) =>
  userController.login(req, res, next)
);

router.post('/logout', authMiddleware, (req, res, next) =>
  userController.logout(req, res, next)
);

export default router;
