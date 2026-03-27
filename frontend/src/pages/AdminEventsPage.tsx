import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Shield, Trash2 } from 'lucide-react';
import { adminService } from '../services';
import { Activity } from '../types';
import { toast } from 'sonner';

export default function AdminEventsPage() {
  const navigate = useNavigate();
  const [events, setEvents] = useState<Activity[]>([]);
  const [loading, setLoading] = useState(true);

  const load = async () => {
    setLoading(true);
    try {
      setEvents(await adminService.listEvents());
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { load(); }, []);

  const remove = async (activityId: string) => {
    if (!confirm('Delete this event permanently?')) return;
    try {
      await adminService.deleteEvent(activityId);
      setEvents(prev => prev.filter(e => e.id !== activityId));
      toast.success('Event deleted');
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to delete event');
    }
  };

  if (loading) {
    return <div className="flex justify-center items-center h-64"><div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>;
  }

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-5xl mx-auto p-4 md:p-6 space-y-4">
        <div>
          <h1 className="text-2xl font-bold flex items-center gap-2"><Shield className="h-6 w-6 text-[#5661f6]" /> Admin Event Control</h1>
          <p className="text-sm text-gray-500">Manage all platform events including imported system events</p>
        </div>

        {events.length === 0 ? (
          <div className="bg-white rounded-2xl p-8 text-center text-gray-500">No events found.</div>
        ) : (
          <div className="space-y-3">
            {events.map((event) => (
              <div key={event.id} className="bg-white rounded-2xl p-4 flex items-center justify-between gap-3">
                <div className="min-w-0">
                  <p className="font-semibold truncate">{event.title}</p>
                  <p className="text-xs text-gray-500 mt-1 truncate">
                    {event.category} · {new Date(event.date).toLocaleDateString('en-SG')} · {event.neighbourhood}
                  </p>
                  <p className="text-xs text-gray-400 mt-1">Source: {event.dataSourceType || 'USER_GENERATED'}</p>
                </div>
                <div className="flex gap-2 shrink-0">
                  <button
                    onClick={() => navigate(`/activities/${event.id}`)}
                    className="px-3 py-1.5 text-xs border border-gray-200 rounded-lg hover:bg-gray-50"
                  >
                    View
                  </button>
                  <button
                    onClick={() => remove(event.id)}
                    className="px-3 py-1.5 text-xs bg-red-50 border border-red-200 text-red-600 rounded-lg hover:bg-red-100 flex items-center gap-1"
                  >
                    <Trash2 className="h-3.5 w-3.5" /> Delete
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
