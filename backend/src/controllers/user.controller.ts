/**
 * GoJio Platform - User Controller
 * UC01: Register, UC02: Login/Logout, UC03: Update Profile
 */
import { Request, Response, NextFunction } from 'express';
import { userService } from '../services/user.service';

export class UserController {
  async register(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await userService.register(req.body);
      res.status(201).json(result);
    } catch (err) { next(err); }
  }

  async login(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { email, password } = req.body;
      const result = await userService.login(email, password);
      res.json(result);
    } catch (err) { next(err); }
  }

  async verifyLoginOtp(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { challengeId, otpCode } = req.body;
      const result = await userService.verifyLoginOtp(challengeId, otpCode);
      res.json(result);
    } catch (err) { next(err); }
  }

  async resendLoginOtp(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { challengeId } = req.body;
      const result = await userService.resendLoginOtp(challengeId);
      res.json(result);
    } catch (err) { next(err); }
  }

  async logout(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const sessionId = req.user?.sessionId;
      if (sessionId) await userService.logout(sessionId);
      res.json({ message: 'Logged out successfully' });
    } catch (err) { next(err); }
  }

  async getCurrentUser(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const user = await userService.getCurrentUser(req.user!.userId);
      res.json(user);
    } catch (err) { next(err); }
  }

  async updateProfile(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const updated = await userService.updateProfile(req.user!.userId, req.body);
      res.json(updated);
    } catch (err) { next(err); }
  }

  async updatePrivacy(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { profileVisibility, messagePermission, locationSharingEnabled } = req.body;
      const updated = await userService.updatePrivacy(
        req.user!.userId,
        profileVisibility,
        messagePermission,
        locationSharingEnabled
      );
      res.json(updated);
    } catch (err) { next(err); }
  }
}

export const userController = new UserController();
