import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { RefreshCw, Shield, Trash2 } from 'lucide-react';
import { adminService } from '../services';
import { Activity } from '../types';
import { toast } from 'sonner';

export default function AdminEventsPage() {
  const navigate = useNavigate();
  const [events, setEvents] = useState<Activity[]>([]);
  const [syncLogs, setSyncLogs] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);

  const load = async () => {
    setLoading(true);
    try {
      const [allEvents, logs] = await Promise.all([
        adminService.listEvents(),
        adminService.getSyncLogs().catch(() => []),
      ]);
      setEvents(allEvents);
      setSyncLogs(logs);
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

  const runSync = async () => {
    setSyncing(true);
    try {
      const result = await adminService.triggerSync();
      toast.success(`Sync done: +${result.added} new, ${result.updated} updated, ${result.flagged} flagged`);
      if (result.errors?.length) {
        toast.warning(`Sync completed with ${result.errors.length} source error(s)`);
      }
      await load();
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to run sync');
    } finally {
      setSyncing(false);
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

        <div className="bg-white rounded-2xl p-4 border border-gray-100">
          <div className="flex items-center justify-between gap-3 flex-wrap">
            <div>
              <p className="font-semibold text-sm text-[#0c1421]">Culture Pass, Eventbrite and government sync</p>
              <p className="text-xs text-gray-500 mt-1">Trigger immediate import and refresh source-backed events in Explore and Admin views.</p>
            </div>
            <button
              onClick={runSync}
              disabled={syncing}
              className="px-3 py-2 text-sm bg-[#5661f6] text-white rounded-lg hover:bg-[#4551e6] disabled:opacity-60 flex items-center gap-2"
            >
              <RefreshCw className={`h-4 w-4 ${syncing ? 'animate-spin' : ''}`} />
              {syncing ? 'Syncing...' : 'Run Sync Now'}
            </button>
          </div>
          {syncLogs.length > 0 && (
            <div className="mt-3 pt-3 border-t border-gray-100">
              <p className="text-xs font-medium text-gray-500 mb-2">Recent sync runs</p>
              <div className="space-y-1.5">
                {syncLogs.slice(0, 3).map((log: any) => (
                  <div key={log.id} className="text-xs text-gray-600 flex items-center justify-between gap-2">
                    <span className="truncate">{log.dataSource?.name || 'Unknown source'} · {log.status}</span>
                    <span className="text-gray-400 shrink-0">+{log.recordsAdded || 0} / ~{log.recordsUpdated || 0}</span>
                  </div>
                ))}
              </div>
            </div>
          )}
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
