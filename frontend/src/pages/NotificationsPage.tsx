import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Bell, Check } from 'lucide-react';
import { notificationService } from '../services';
import { useSocket } from '../contexts/SocketContext';
import { motion } from 'motion/react';

function fmtAgo(d: Date) {
  const m = Math.floor((Date.now() - new Date(d).getTime()) / 60000);
  if (m < 1) return 'Just now'; if (m < 60) return `${m}m ago`;
  const h = Math.floor(m / 60); if (h < 24) return `${h}h ago`;
  return `${Math.floor(h / 24)}d ago`;
}

const typeIcon = (t: string) => ({ CONNECTION_REQUEST:'🤝', REQUEST_ACCEPTED:'✅', REQUEST_DECLINED:'❌',
  INTEREST_MATCH:'⭐', ACTIVITY_UPDATE:'📅', ACTIVITY_CANCELLED:'🚫', MESSAGE:'💬', SYSTEM:'🔔',
  connection:'🤝', activity:'📅', message:'💬', interest:'⭐' }[t] || '🔔');

export default function NotificationsPage() {
  const navigate = useNavigate();
  const { refreshBadges } = useSocket();
  const [notifications, setNotifications] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [unreadCount, setUnreadCount] = useState(0);

  const loadNotifications = async () => {
    try {
      const res = await notificationService.getNotifications();
      setNotifications(res.notifications || []);
      setUnreadCount(res.unreadCount || 0);
    } finally { setLoading(false); }
  };

  useEffect(() => { loadNotifications(); }, []);

  const handleClick = async (notif: any) => {
    if (!notif.isRead) {
      await notificationService.markAsRead(String(notif.id));
      setNotifications(ns => ns.map(n => n.id === notif.id ? { ...n, isRead: true } : n));
      setUnreadCount(c => Math.max(c - 1, 0));
      refreshBadges();
    }
    if (notif.relatedActivityId) navigate(`/activities/${notif.relatedActivityId}`);
    else if (notif.relatedConnectionId) navigate(`/messages/${notif.relatedConnectionId}`);
  };

  const markAll = async () => {
    await notificationService.markAllAsRead();
    setNotifications(ns => ns.map(n => ({ ...n, isRead: true })));
    setUnreadCount(0);
    refreshBadges();
  };

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-3xl mx-auto p-4 md:p-6 space-y-5">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold">Notifications</h1>
            <p className="text-sm text-gray-500 mt-0.5">{unreadCount} unread</p>
          </div>
          {unreadCount > 0 && (
            <button onClick={markAll} className="flex items-center gap-2 px-3 py-1.5 border rounded-lg text-sm hover:bg-gray-50 transition-colors">
              <Check className="h-4 w-4" /> Mark all read
            </button>
          )}
        </div>

        {loading ? (
          <div className="flex justify-center py-16"><div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>
        ) : notifications.length === 0 ? (
          <div className="bg-white rounded-2xl p-12 text-center">
            <Bell className="h-10 w-10 text-gray-200 mx-auto mb-3" />
            <p className="text-gray-500">You're all caught up!</p>
          </div>
        ) : (
          <div className="space-y-2">
            {notifications.map((notif, i) => (
              <motion.div key={notif.id} initial={{ opacity: 0, x: -16 }} animate={{ opacity: 1, x: 0 }} transition={{ delay: i * 0.04 }}>
                <div onClick={() => handleClick(notif)}
                  className={`bg-white rounded-2xl p-4 cursor-pointer hover:shadow-md transition-all flex gap-4 ${!notif.isRead ? 'border border-[#5661f6]/20' : ''}`}>
                  <div className={`w-12 h-12 rounded-full flex items-center justify-center text-2xl flex-shrink-0 ${!notif.isRead ? 'bg-[#5661f6]/10' : 'bg-gray-100'}`}>
                    {typeIcon(notif.type)}
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="flex items-start justify-between gap-2">
                      <p className="font-semibold text-sm">{notif.title}</p>
                      {!notif.isRead && <div className="w-2 h-2 rounded-full bg-[#5661f6] flex-shrink-0 mt-1.5" />}
                    </div>
                    <p className="text-sm text-gray-600 mt-0.5">{notif.description}</p>
                    {notif.type === 'REQUEST_ACCEPTED' && notif.relatedConnectionId && (
                      <button
                        onClick={(e) => { e.stopPropagation(); navigate(`/messages/${notif.relatedConnectionId}`); }}
                        className="mt-2 text-xs font-medium text-[#5661f6] hover:underline"
                      >
                        Open chat
                      </button>
                    )}
                    <p className="text-xs text-gray-400 mt-1">{fmtAgo(notif.createdAt)}</p>
                  </div>
                </div>
              </motion.div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
