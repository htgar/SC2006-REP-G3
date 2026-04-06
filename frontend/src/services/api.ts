/**
 * Axios API client — adds JWT auth header and handles 401/errors globally
 */
import axios from 'axios';
import { resolveApiUrl } from '../lib/api-url';

const apiClient = axios.create({
  baseURL: resolveApiUrl(),
  headers: { 'Content-Type': 'application/json' },
  withCredentials: true,
});

// Attach token from localStorage on every request
apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('gojio_token');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

// Global error handling
apiClient.interceptors.response.use(
  (res) => res,
  (err) => {
    if (err.response?.status === 401) {
      localStorage.removeItem('gojio_token');
      localStorage.removeItem('gojio_user');
      window.location.href = '/login';
    }
    return Promise.reject(err);
  }
);

export default apiClient;
