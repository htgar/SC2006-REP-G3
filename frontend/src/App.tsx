import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { Toaster } from 'sonner';
import { AuthProvider } from './contexts/AuthContext';
import { SocketProvider } from './contexts/SocketContext';
import MainLayout from './components/common/MainLayout';
import AuthLayout from './components/common/AuthLayout';
import ProtectedRoute from './components/common/ProtectedRoute';
import OrganiserRoute from './components/common/OrganiserRoute';

import {
  LoginPage, RegisterPage, HomePage, ExplorePage, ActivityDetailPage,
  MessagesPage, NotificationsPage, SettingsPage,
  CreateActivityPage, EditActivityPage, MyActivitiesPage, AnalyticsDashboardPage, AdminEventsPage,
} from './pages';

function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <SocketProvider>
          <Routes>
            {/* Public auth routes */}
            <Route element={<AuthLayout />}>
              <Route path="/login" element={<LoginPage />} />
              <Route path="/register" element={<RegisterPage />} />
            </Route>

            {/* App routes inside main layout */}
            <Route element={<MainLayout />}>
              {/* Public */}
              <Route path="/home" element={<HomePage />} />
              <Route path="/explore" element={<ExplorePage />} />
              <Route path="/activities/:activityId" element={<ActivityDetailPage />} />

              {/* Protected (logged in) */}
              <Route element={<ProtectedRoute />}>
                <Route path="/messages" element={<MessagesPage />} />
                <Route path="/messages/:connectionId" element={<MessagesPage />} />
                <Route path="/notifications" element={<NotificationsPage />} />
                <Route path="/settings" element={<SettingsPage />} />
                <Route path="/activity" element={<MyActivitiesPage />} />
                <Route path="/activity/participant" element={<MyActivitiesPage />} />
                <Route path="/activity/create" element={<CreateActivityPage />} />
                <Route path="/activities/:activityId/edit" element={<EditActivityPage />} />
                <Route path="/analytics" element={<AnalyticsDashboardPage />} />
                <Route path="/analytics/:activityId" element={<AnalyticsDashboardPage />} />
              </Route>

              {/* Admin-only */}
              <Route element={<OrganiserRoute />}>
                <Route path="/admin/events" element={<AdminEventsPage />} />
              </Route>
            </Route>

            {/* Redirects */}
            <Route path="/" element={<Navigate to="/home" replace />} />
            <Route path="*" element={<Navigate to="/home" replace />} />
          </Routes>

          <Toaster position="top-right" richColors />
        </SocketProvider>
      </AuthProvider>
    </BrowserRouter>
  );
}

export default App;
