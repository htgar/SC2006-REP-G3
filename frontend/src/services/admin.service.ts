import apiClient from './api';
import { Activity, mapBackendActivity } from '../types';

export const adminService = {
  async listEvents(): Promise<Activity[]> {
    const res = await apiClient.get('/admin/events');
    return (res.data || []).map(mapBackendActivity);
  },

  async deleteEvent(activityId: string): Promise<void> {
    await apiClient.delete(`/admin/events/${activityId}`);
  },

  async updateEventStatus(activityId: string, status: 'DRAFT' | 'PUBLISHED' | 'CANCELLED' | 'COMPLETED'): Promise<Activity> {
    const res = await apiClient.patch(`/admin/events/${activityId}/status`, { status });
    return mapBackendActivity(res.data);
  },

  async triggerSync(): Promise<{ message: string; added: number; updated: number; flagged: number; errors: string[] }> {
    const res = await apiClient.post('/admin/sync');
    return res.data;
  },

  async getSyncLogs(): Promise<any[]> {
    const res = await apiClient.get('/admin/sync/logs');
    return res.data || [];
  },
};
