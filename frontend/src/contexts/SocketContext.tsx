/**
 * SocketContext — manages the Socket.io connection
 * Provides real-time badge updates and message events
 */
import React, { createContext, useContext, useEffect, useRef, useState, ReactNode } from 'react';
import { io, Socket } from 'socket.io-client';
import { useAuth } from './AuthContext';

interface BadgeCounts {
  messages: number;
  requests: number;
  notifications: number;
}

interface SocketContextType {
  socket: Socket | null;
  isConnected: boolean;
  badges: BadgeCounts;
  refreshBadges: () => void;
  joinConversation: (connectionId: string) => void;
  leaveConversation: (connectionId: string) => void;
  onMessage: (handler: (msg: any) => void) => () => void;
  onNotification: (handler: (notif: any) => void) => () => void;
}

const SocketContext = createContext<SocketContextType | undefined>(undefined);

const SOCKET_URL = import.meta.env.VITE_API_URL?.replace('/api', '') || 'http://localhost:3001';

export function SocketProvider({ children }: { children: ReactNode }) {
  const { user, isAuthenticated } = useAuth();
  const socketRef = useRef<Socket | null>(null);
  const [isConnected, setIsConnected] = useState(false);
  const [badges, setBadges] = useState<BadgeCounts>({ messages: 0, requests: 0, notifications: 0 });

  useEffect(() => {
    if (!isAuthenticated) {
      socketRef.current?.disconnect();
      socketRef.current = null;
      setIsConnected(false);
      return;
    }

    const token = localStorage.getItem('gojio_token');
    if (!token) return;

    const socket = io(SOCKET_URL, {
      auth: { token },
      transports: ['websocket', 'polling'],
    });

    socketRef.current = socket;

    socket.on('connect', () => {
      setIsConnected(true);
      socket.emit('badges:get');
    });
    socket.on('disconnect', () => setIsConnected(false));
    socket.on('badge:update', (data: BadgeCounts) => setBadges(data));

    return () => {
      socket.disconnect();
      socketRef.current = null;
    };
  }, [isAuthenticated]);

  const refreshBadges = () => socketRef.current?.emit('badges:get');

  const joinConversation = (connectionId: string) =>
    socketRef.current?.emit('join:conversation', connectionId);

  const leaveConversation = (connectionId: string) =>
    socketRef.current?.emit('leave:conversation', connectionId);

  const onMessage = (handler: (msg: any) => void) => {
    socketRef.current?.on('message:new', handler);
    return () => { socketRef.current?.off('message:new', handler); };
  };

  const onNotification = (handler: (notif: any) => void) => {
    socketRef.current?.on('notification:new', handler);
    return () => { socketRef.current?.off('notification:new', handler); };
  };

  return (
    <SocketContext.Provider value={{
      socket: socketRef.current,
      isConnected,
      badges,
      refreshBadges,
      joinConversation,
      leaveConversation,
      onMessage,
      onNotification,
    }}>
      {children}
    </SocketContext.Provider>
  );
}

export function useSocket() {
  const ctx = useContext(SocketContext);
  if (!ctx) throw new Error('useSocket must be used within SocketProvider');
  return ctx;
}
