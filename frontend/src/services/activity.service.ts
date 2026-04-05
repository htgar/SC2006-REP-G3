import apiClient from './api';
import { Activity, mapBackendActivity, ActivityFilterParams } from '../types';

export const activityService = {
  async browse(params: ActivityFilterParams = {}): Promise<{ activities: Activity[]; total: number }> {
    const res = await apiClient.get('/activities', { params });
    return {
      activities: (res.data.activities || []).map(mapBackendActivity),
      total: res.data.total || 0,
    };
  },

  async getById(id: string): Promise<Activity> {
    const res = await apiClient.get(`/activities/${id}`);
    return mapBackendActivity(res.data);
  },

  async create(data: FormData): Promise<Activity> {
    const res = await apiClient.post('/activities', data, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
    return mapBackendActivity(res.data);
  },

  async update(id: string, data: any): Promise<Activity> {
    const res = await apiClient.patch(`/activities/${id}`, data);
    return mapBackendActivity(res.data);
  },

  async delete(id: string): Promise<void> {
    await apiClient.delete(`/activities/${id}`);
  },

  async addImages(id: string, files: File[]): Promise<any[]> {
    const data = new FormData();
    files.forEach(f => data.append('images', f));
    const res = await apiClient.post(`/activities/${id}/images`, data, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
    return res.data;
  },

  async deleteImage(activityId: string, imageId: number): Promise<void> {
    await apiClient.delete(`/activities/${activityId}/images/${imageId}`);
  },

  async getMyActivities(): Promise<Activity[]> {
    const res = await apiClient.get('/activities/mine');
    return (res.data || []).map(mapBackendActivity);
  },

  async getMyInterests(): Promise<Activity[]> {
    const res = await apiClient.get('/activities/participant/interests');
    return (res.data || []).map(mapBackendActivity);
  },
};
