import apiClient from './api';

export const analyticsService = {
  async getOrganiserSummary() {
    const res = await apiClient.get('/analytics/summary');
    return res.data;
  },

  async getActivityAnalytics(activityId: string) {
    const res = await apiClient.get(`/analytics/${activityId}`);
    return res.data;
  },
};
