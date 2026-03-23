/**
 * GoJio Platform - User Service
 * UC01: Register, UC02: Login/Logout, UC03: Update Profile
 */
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { v4 as uuidv4 } from 'uuid';
import { config } from '../config';
import { ValidationError, ConflictError, AuthenticationError, NotFoundError } from '../middleware/errorHandler';

const BCRYPT_ROUNDS = 10;
const SESSION_MINUTES = 30;

export class UserService {
  constructor(private prisma: any) {}

  validateEmail(email: string): boolean {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  }

  validatePassword(password: string): boolean {
    // FR 1.1.3: min 8 chars, 1 uppercase, 1 lowercase, 1 number
    return /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/.test(password);
  }

  private sanitizeUser(user: any) {
    const { pwHash, ...safe } = user;
    return safe;
  }

  async register(formData: {
    email: string;
    password: string;
    name: string;
    role: string;
    planningArea: string;
    interestPreferences?: string[];
    locationSharingEnabled?: boolean;
    organisationName?: string;
  }): Promise<{ user: any; token: string }> {
    if (!this.validateEmail(formData.email)) {
      throw new ValidationError('Invalid email format');
    }
    if (!this.validatePassword(formData.password)) {
      throw new ValidationError(
        'Password must be at least 8 characters with at least one uppercase letter, one lowercase letter, and one number'
      );
    }

    const existing = await this.prisma.user.findUnique({ where: { email: formData.email } });
    if (existing) {
      throw new ConflictError('Email already registered. Please use a different email or log in.');
    }

    const pwHash = await bcrypt.hash(formData.password, BCRYPT_ROUNDS);
    const role = formData.role === 'ORGANISER' ? UserRole.ORGANISER : UserRole.PARTICIPANT;
    const preferences = (formData.interestPreferences || []) as ActivityCategory[];

    const user = await this.prisma.user.create({
      data: {
        email: formData.email,
        name: formData.name,
        pwHash,
        role,
        planningArea: formData.planningArea,
        interestPreferences: preferences,
        locationSharingEnabled: formData.locationSharingEnabled ?? true,
        organisationName: formData.organisationName,
      },
    });

    const { sessionId, token } = await this.createSession(user.id);
    return { user: this.sanitizeUser(user), token };
  }

  async login(email: string, password: string): Promise<{ user: any; token: string }> {
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) {
      throw new AuthenticationError('Invalid email or password');
    }
    const match = await bcrypt.compare(password, user.pwHash);
    if (!match) {
      throw new AuthenticationError('Invalid email or password');
    }
    const { token } = await this.createSession(user.id);
    return { user: this.sanitizeUser(user), token };
  }

  async logout(sessionId: string): Promise<void> {
    await this.prisma.userSession.updateMany({
      where: { id: sessionId },
      data: { isActive: false },
    });
  }

  async createSession(userId: number): Promise<{ sessionId: string; token: string }> {
    const sessionId = uuidv4();
    const expiresAt = new Date(Date.now() + SESSION_MINUTES * 60 * 1000);

    await this.prisma.userSession.create({
      data: { id: sessionId, userId, expiresAt },
    });

    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    const token = jwt.sign(
      { userId, email: user!.email, role: user!.role, sessionId },
      config.jwtSecret,
      { expiresIn: `${SESSION_MINUTES}m` }
    );
    return { sessionId, token };
  }

  async getUserById(userId: number): Promise<any> {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) throw new NotFoundError('User');
    return this.sanitizeUser(user);
  }

  async getCurrentUser(userId: number): Promise<any> {
    return this.getUserById(userId);
  }

  async updateProfile(
    userId: number,
    profileData: {
      name?: string;
      planningArea?: string;
      interestPreferences?: string[];
      role?: string;
      organisationName?: string;
    }
  ): Promise<any> {
    const data: any = {};
    if (profileData.name) data.name = profileData.name;
    if (profileData.planningArea) data.planningArea = profileData.planningArea;
    if (profileData.interestPreferences) data.interestPreferences = profileData.interestPreferences;
    if (profileData.organisationName !== undefined) data.organisationName = profileData.organisationName;
    if (profileData.role) {
      data.role = profileData.role === 'ORGANISER' ? UserRole.ORGANISER : UserRole.PARTICIPANT;
    }

    const updated = await this.prisma.user.update({ where: { id: userId }, data });
    return this.sanitizeUser(updated);
  }

  async updatePrivacy(
    userId: number,
    profileVisibility: string,
    messagePermission: string,
    locationSharingEnabled: boolean
  ): Promise<any> {
    const updated = await this.prisma.user.update({
      where: { id: userId },
      data: {
        profileVisibility: profileVisibility as VisibilityLevel,
        messagePermission: messagePermission as MessagePermission,
        locationSharingEnabled,
      },
    });
    return this.sanitizeUser(updated);
  }
}

import prisma from '../utils/prisma';
import { ActivityCategory, VisibilityLevel, MessagePermission, UserRole } from '../types/prisma-enums';
export const userService = new UserService(prisma);
