/**
 * AuthContext — manages current user, login/logout/register
 * Wired to the real backend via authService
 */
import React, { createContext, useContext, useState, useEffect, useCallback, ReactNode } from 'react';
import { authService } from '../services';
import { User, LoginRequest, RegisterRequest, LoginChallengeResponse, VerifyOtpRequest } from '../types';

interface AuthContextType {
  user: User | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  login: (data: LoginRequest) => Promise<LoginChallengeResponse>;
  verifyLoginOtp: (data: VerifyOtpRequest) => Promise<void>;
  resendLoginOtp: (challengeId: string) => Promise<LoginChallengeResponse>;
  register: (data: RegisterRequest) => Promise<void>;
  logout: () => Promise<void>;
  updateUser: (user: User) => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  // Restore session on mount
  useEffect(() => {
    const restore = async () => {
      try {
        const current = await authService.getCurrentUser();
        setUser(current);
      } catch {
        setUser(null);
      } finally {
        setIsLoading(false);
      }
    };
    restore();
  }, []);

  const login = useCallback(async (data: LoginRequest) => {
    const challenge = await authService.login(data);
    return challenge;
  }, []);

  const verifyLoginOtp = useCallback(async (data: VerifyOtpRequest) => {
    const { user } = await authService.verifyLoginOtp(data);
    setUser(user);
  }, []);

  const resendLoginOtp = useCallback(async (challengeId: string) => {
    return authService.resendLoginOtp({ challengeId });
  }, []);

  const register = useCallback(async (data: RegisterRequest) => {
    const { user } = await authService.register(data);
    setUser(user);
  }, []);

  const logout = useCallback(async () => {
    await authService.logout();
    setUser(null);
  }, []);

  const updateUser = useCallback((updated: User) => {
    setUser(updated);
    localStorage.setItem('gojio_user', JSON.stringify(updated));
  }, []);

  return (
    <AuthContext.Provider value={{
      user,
      isAuthenticated: !!user,
      isLoading,
      login,
      verifyLoginOtp,
      resendLoginOtp,
      register,
      logout,
      updateUser,
    }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
