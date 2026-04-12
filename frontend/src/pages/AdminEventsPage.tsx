import { useEffect, useState, useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import { RefreshCw, Shield, Trash2, Search, X, Pencil } from 'lucide-react';
import { adminService } from '../services';
import { Activity } from '../types';
import { toast } from 'sonner';

const STATUS_OPTIONS = ['All', 'PUBLISHED', 'DRAFT', 'CANCELLED', 'COMPLETED'];
const DATE_OPTIONS = ['All', 'Upcoming', 'Past'];
const SOURCE_OPTIONS = ['All', 'User Created', 'SG Culture Pass', 'Esplanade Events', 'The Kallang Events', 'Eventbrite Singapore Events'];

const STATUS_BADGE: Record<string, string> = {
  PUBLISHED: 'bg-green-100 text-green-700',
  DRAFT: 'bg-gray-100 text-gray-600',
  CANCELLED: 'bg-red-100 text-red-600',
  COMPLETED: 'bg-blue-100 text-blue-700',
};

function Pill({ label, active, onClick }: { label: string; active: boolean; onClick: () => void }) {
  return (
    <button
      onClick={onClick}
      className={`px-2.5 py-1 rounded-full text-xs font-medium border transition-colors whitespace-nowrap ${
        active ? 'bg-[#5661f6] text-white border-[#5661f6]' : 'bg-white text-gray-600 border-gray-200 hover:border-[#5661f6] hover:text-[#5661f6]'
      }`}
    >
      {label}
    </button>
  );
}

export default function AdminEventsPage() {
  const navigate = useNavigate();
  const [events, setEvents] = useState<Activity[]>([]);
  const [syncLogs, setSyncLogs] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [dateFilter, setDateFilter] = useState('All');
  const [sourceFilter, setSourceFilter] = useState('All');
  const [sortDate, setSortDate] = useState<'desc' | 'asc'>('desc');

  const isFiltered = search || statusFilter !== 'All' || dateFilter !== 'All' || sourceFilter !== 'All';

  const clearFilters = () => { setSearch(''); setStatusFilter('All'); setDateFilter('All'); setSourceFilter('All'); };

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    const now = new Date();
    const result = events.filter(e => {
      if (q && !e.title.toLowerCase().includes(q) &&
          !e.category?.toLowerCase().includes(q) &&
          !e.neighbourhood?.toLowerCase().includes(q)) return false;
      if (statusFilter !== 'All' && e.status !== statusFilter) return false;
      if (dateFilter === 'Upcoming' && new Date(e.date) < now) return false;
      if (dateFilter === 'Past' && new Date(e.date) >= now) return false;
      const src = e.sourceName || 'User Created';
      if (sourceFilter !== 'All' && src !== sourceFilter) return false;
      return true;
    });
    result.sort((a, b) => {
      const diff = new Date(a.date).getTime() - new Date(b.date).getTime();
      return sortDate === 'desc' ? -diff : diff;
    });
    return result;
  }, [events, search, statusFilter, dateFilter, sourceFilter, sortDate]);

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
      if (result.errors?.length) toast.warning(`Sync completed with ${result.errors.length} source error(s)`);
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

        {/* Sync card */}
        <div className="bg-white rounded-2xl p-4 border border-gray-100">
          <div className="flex items-center justify-between gap-3 flex-wrap">
            <div>
              <p className="font-semibold text-sm text-[#0c1421]">Culture Pass, Eventbrite and government sync</p>
              <p className="text-xs text-gray-500 mt-1">Trigger immediate import and refresh source-backed events.</p>
            </div>
            <button onClick={runSync} disabled={syncing}
              className="px-3 py-2 text-sm bg-[#5661f6] text-white rounded-lg hover:bg-[#4551e6] disabled:opacity-60 flex items-center gap-2">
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

        {/* Search */}
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-gray-400 pointer-events-none" />
          <input type="text" placeholder="Search by title, category or area…"
            value={search} onChange={e => setSearch(e.target.value)}
            className="w-full pl-9 pr-9 py-2.5 rounded-xl border border-gray-200 bg-white text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/30" />
          {search && (
            <button onClick={() => setSearch('')} className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600">
              <X className="h-4 w-4" />
            </button>
          )}
        </div>

        {/* Filter pills */}
        <div className="bg-white rounded-2xl p-3 space-y-2.5 border border-gray-100">
          <div className="flex items-center gap-2 flex-wrap">
            <span className="text-xs font-medium text-gray-400 w-12 shrink-0">Status</span>
            {STATUS_OPTIONS.map(s => (
              <Pill key={s} label={s === 'All' ? 'All' : s.charAt(0) + s.slice(1).toLowerCase()}
                active={statusFilter === s} onClick={() => setStatusFilter(s)} />
            ))}
          </div>
          <div className="flex items-center gap-2 flex-wrap">
            <span className="text-xs font-medium text-gray-400 w-12 shrink-0">Date</span>
            {DATE_OPTIONS.map(d => (
              <Pill key={d} label={d} active={dateFilter === d} onClick={() => setDateFilter(d)} />
            ))}
          </div>
          <div className="flex items-center gap-2 flex-wrap">
            <span className="text-xs font-medium text-gray-400 w-12 shrink-0">Source</span>
            {SOURCE_OPTIONS.map(s => (
              <Pill key={s} label={s === 'Eventbrite Singapore Events' ? 'Eventbrite' :
                s === 'The Kallang Events' ? 'The Kallang' :
                s === 'Esplanade Events' ? 'Esplanade' : s}
                active={sourceFilter === s} onClick={() => setSourceFilter(s)} />
            ))}
          </div>
          {isFiltered && (
            <div className="pt-1 border-t border-gray-100">
              <button onClick={clearFilters} className="text-xs text-[#5661f6] hover:underline flex items-center gap-1">
                <X className="h-3 w-3" /> Clear all filters
              </button>
            </div>
          )}
        </div>

        {/* Results */}
        {filtered.length === 0 ? (
          <div className="bg-white rounded-2xl p-8 text-center text-gray-500">
            {isFiltered ? 'No events match the current filters.' : 'No events found.'}
          </div>
        ) : (
          <div className="space-y-3">
            <div className="flex items-center justify-between px-1">
              <p className="text-xs text-gray-400">{filtered.length} of {events.length} events</p>
              <button onClick={() => setSortDate(s => s === 'desc' ? 'asc' : 'desc')}
                className="text-xs text-[#5661f6] hover:underline flex items-center gap-1">
                {sortDate === 'desc' ? '↓ Latest first' : '↑ Oldest first'}
              </button>
            </div>
            {filtered.map((event) => (
              <div key={event.id} className="bg-white rounded-2xl p-4 flex items-center justify-between gap-3">
                <div className="min-w-0">
                  <div className="flex items-center gap-2 flex-wrap">
                    <p className="font-semibold truncate">{event.title}</p>
                    {event.status && (
                      <span className={`text-[10px] font-semibold px-2 py-0.5 rounded-full shrink-0 ${STATUS_BADGE[event.status] || 'bg-gray-100 text-gray-500'}`}>
                        {event.status.charAt(0) + event.status.slice(1).toLowerCase()}
                      </span>
                    )}
                  </div>
                  <p className="text-xs text-gray-500 mt-1 truncate">
                    {event.category} · {new Date(event.date).toLocaleDateString('en-SG', { timeZone: 'Asia/Singapore' })} · {event.neighbourhood}
                  </p>
                  <p className="text-xs text-gray-400 mt-0.5">{event.sourceName || 'User Created'}</p>
                </div>
                <div className="flex gap-2 shrink-0">
                  <button onClick={() => navigate(`/activities/${event.id}`)}
                    className="px-3 py-1.5 text-xs border border-gray-200 rounded-lg hover:bg-gray-50">
                    View
                  </button>
                  <button onClick={() => navigate(`/activities/${event.id}/edit`, { state: { from: 'admin' } })}
                    className="px-3 py-1.5 text-xs bg-[#5661f6]/10 border border-[#5661f6]/20 text-[#5661f6] rounded-lg hover:bg-[#5661f6]/20 flex items-center gap-1">
                    <Pencil className="h-3.5 w-3.5" /> Edit
                  </button>
                  <button onClick={() => remove(event.id)}
                    className="px-3 py-1.5 text-xs bg-red-50 border border-red-200 text-red-600 rounded-lg hover:bg-red-100 flex items-center gap-1">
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
