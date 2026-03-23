import apiClient from './api';

export const messageService = {
  async getConversations() {
    const res = await apiClient.get('/messages/conversations');
    return res.data;
  },

  async getMessages(connectionId: string, page = 1, limit = 50) {
    const res = await apiClient.get(`/messages/${connectionId}`, { params: { page, limit } });
    return res.data;
  },

  async sendMessage(connectionId: string, content: string) {
    const res = await apiClient.post(`/messages/${connectionId}`, { content });
    return res.data;
  },

  async markAsRead(connectionId: string) {
    await apiClient.post(`/messages/${connectionId}/read`);
  },

  async getUnreadCount(): Promise<number> {
    const res = await apiClient.get('/messages/unread');
    return res.data.unreadCount;
  },
};
