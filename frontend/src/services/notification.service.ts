import apiClient from './api';

export const notificationService = {
  async getNotifications(page = 1) {
    const res = await apiClient.get('/notifications', { params: { page } });
    return res.data;
  },

  async markAsRead(id: string) {
    await apiClient.post(`/notifications/${id}/read`);
  },

  async markAllAsRead() {
    await apiClient.post('/notifications/read-all');
  },

  async getBadgeCounts(): Promise<{ messages: number; requests: number; notifications: number }> {
    const res = await apiClient.get('/notifications/badges');
    return res.data;
  },
};
