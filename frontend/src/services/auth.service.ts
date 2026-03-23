import apiClient from './api';
import { mapBackendUser, User, LoginRequest, RegisterRequest } from '../types';

export const authService = {
  async login(data: LoginRequest): Promise<{ user: User; token: string }> {
    const res = await apiClient.post('/auth/login', data);
    const user = mapBackendUser(res.data.user);
    localStorage.setItem('gojio_token', res.data.token);
    localStorage.setItem('gojio_user', JSON.stringify(user));
    return { user, token: res.data.token };
  },

  async register(data: RegisterRequest): Promise<{ user: User; token: string }> {
    const res = await apiClient.post('/auth/register', data);
    const user = mapBackendUser(res.data.user);
    localStorage.setItem('gojio_token', res.data.token);
    localStorage.setItem('gojio_user', JSON.stringify(user));
    return { user, token: res.data.token };
  },

  async logout(): Promise<void> {
    try { await apiClient.post('/auth/logout'); } catch {}
    localStorage.removeItem('gojio_token');
    localStorage.removeItem('gojio_user');
  },

  async getCurrentUser(): Promise<User | null> {
    const token = localStorage.getItem('gojio_token');
    if (!token) return null;
    try {
      const res = await apiClient.get('/users/me');
      return mapBackendUser(res.data);
    } catch {
      localStorage.removeItem('gojio_token');
      localStorage.removeItem('gojio_user');
      return null;
    }
  },

  async updateProfile(data: Partial<User>): Promise<User> {
    const payload: any = {};
    if (data.name) payload.name = data.name;
    if (data.neighbourhood) payload.planningArea = data.neighbourhood;
    if (data.interestPreferences) payload.interestPreferences = data.interestPreferences;
    if (data.role) payload.role = data.role;
    const res = await apiClient.patch('/users/me/profile', payload);
    return mapBackendUser(res.data);
  },

  async updatePrivacy(data: { profileVisibility?: string; messagePermission?: string; locationSharingEnabled?: boolean }): Promise<User> {
    const res = await apiClient.patch('/users/me/privacy', data);
    return mapBackendUser(res.data);
  },
};
