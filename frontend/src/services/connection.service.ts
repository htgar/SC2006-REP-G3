import apiClient from './api';

export const connectionService = {
  async expressInterest(activityId: string) {
    const res = await apiClient.post(`/connections/interests/${activityId}`);
    return res.data;
  },

  async withdrawInterest(activityId: string) {
    await apiClient.delete(`/connections/interests/${activityId}`);
  },

  async checkInterest(activityId: string): Promise<boolean> {
    const res = await apiClient.get(`/connections/interests/${activityId}/status`);
    return res.data.isInterested;
  },

  async findNeighbours(activityId: string, radiusKm?: number) {
    const res = await apiClient.get(`/connections/neighbours/${activityId}`, {
      params: radiusKm ? { radiusKm } : {},
    });
    return res.data;
  },

  async sendRequest(receiverId: string, activityId: string, personalMessage?: string) {
    const res = await apiClient.post('/connections/requests', { receiverId, activityId, personalMessage });
    return res.data;
  },

  async broadcastRequest(activityId: string, personalMessage?: string) {
    const res = await apiClient.post('/connections/requests/broadcast', { activityId, personalMessage });
    return res.data;
  },

  async getPendingRequests() {
    const res = await apiClient.get('/connections/requests/pending');
    return res.data;
  },

  async acceptRequest(requestId: string) {
    const res = await apiClient.post(`/connections/requests/${requestId}/accept`);
    return res.data;
  },

  async declineRequest(requestId: string) {
    const res = await apiClient.post(`/connections/requests/${requestId}/decline`);
    return res.data;
  },

  async cancelRequest(requestId: string) {
    const res = await apiClient.delete(`/connections/requests/${requestId}`);
    return res.data;
  },

  async getConnections() {
    const res = await apiClient.get('/connections');
    return res.data;
  },

  async getActivityParticipants(activityId: string) {
    const res = await apiClient.get(`/connections/participants/${activityId}`);
    return res.data;
  },

  async startDirectChat(participantId: string, activityId: string): Promise<{ connectionId: number }> {
    const res = await apiClient.post('/connections/direct', { participantId, activityId });
    return res.data;
  },
};
