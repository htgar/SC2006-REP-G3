/**
 * Auth Routes - UC01: Register, UC02: Login/Logout
 */
import { Router } from 'express';
import { z } from 'zod';
import { userController } from '../controllers';
import {
  validateBody,
  authMiddleware,
  limitOtpLoginByIp,
  limitOtpVerifyByIp,
  limitOtpResendByIp,
} from '../middleware';

const router = Router();

const registerSchema = z.object({
  email: z.string().email('Invalid email format'),
  password: z.string().min(8, 'Password must be at least 8 characters'),
  name: z.string().min(1, 'Name is required').max(100),
  planningArea: z.string().min(1, 'Planning area is required'),
  interestPreferences: z.array(z.string()).optional(),
  locationSharingEnabled: z.boolean().optional(),
  organisationName: z.string().optional(),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1, 'Password is required'),
});

const verifyOtpSchema = z.object({
  challengeId: z.string().min(1),
  otpCode: z.string().regex(/^\d{6}$/, 'OTP code must be 6 digits'),
});

const resendOtpSchema = z.object({
  challengeId: z.string().min(1),
});

router.post('/register', validateBody(registerSchema), (req, res, next) =>
  userController.register(req, res, next)
);

router.post('/login', limitOtpLoginByIp, validateBody(loginSchema), (req, res, next) =>
  userController.login(req, res, next)
);

router.post('/login/verify-otp', limitOtpVerifyByIp, validateBody(verifyOtpSchema), (req, res, next) =>
  userController.verifyLoginOtp(req, res, next)
);

router.post('/login/resend-otp', limitOtpResendByIp, validateBody(resendOtpSchema), (req, res, next) =>
  userController.resendLoginOtp(req, res, next)
);

router.post('/logout', authMiddleware, (req, res, next) =>
  userController.logout(req, res, next)
);

export default router;
