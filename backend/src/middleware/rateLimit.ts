import { Request, Response, NextFunction } from 'express';
import { config } from '../config';
import { ValidationError } from './errorHandler';

type Counter = { count: number; resetAt: number };

const buckets = new Map<string, Counter>();

function cleanup(now: number): void {
  for (const [key, entry] of buckets.entries()) {
    if (entry.resetAt <= now) buckets.delete(key);
  }
}

function getClientIp(req: Request): string {
  const xff = req.headers['x-forwarded-for'];
  if (typeof xff === 'string' && xff.length > 0) return xff.split(',')[0].trim();
  return req.ip || req.socket.remoteAddress || 'unknown';
}

function createIpRateLimiter(scope: string, maxAttempts: number) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const now = Date.now();
    cleanup(now);

    const ip = getClientIp(req);
    const windowMs = config.otpIpWindowSeconds * 1000;
    const key = `${scope}:${ip}`;

    const existing = buckets.get(key);
    if (!existing || existing.resetAt <= now) {
      buckets.set(key, { count: 1, resetAt: now + windowMs });
      return next();
    }

    existing.count += 1;
    if (existing.count > maxAttempts) {
      const retryAfter = Math.max(1, Math.ceil((existing.resetAt - now) / 1000));
      return next(new ValidationError(`Too many requests. Try again in ${retryAfter}s`));
    }

    return next();
  };
}

export const limitOtpLoginByIp = createIpRateLimiter('otp-login', config.otpIpMaxLoginAttempts);
export const limitOtpVerifyByIp = createIpRateLimiter('otp-verify', config.otpIpMaxVerifyAttempts);
export const limitOtpResendByIp = createIpRateLimiter('otp-resend', config.otpIpMaxResendAttempts);
