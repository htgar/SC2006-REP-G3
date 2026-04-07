import { useState, useEffect, useCallback } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { MapIcon, List, Bike } from 'lucide-react';
import { activityService, connectionService } from '../services';
import { Activity, getActivityFallback } from '../types';
import { useAuth } from '../contexts/AuthContext';
import { ActivityCard } from '../components/activities/ActivityCard';
import { ActivityMap } from '../components/activities/ActivityMap';
import { FilterPanel, FilterState } from '../components/activities/FilterPanel';
import { motion } from 'motion/react';
import { ActivityDetailPanel } from './ActivityDetailPage';

const defaultFilters: FilterState = {
  category: 'All', planningArea: 'All', radiusKm: 'All',
  hasInterestedNeighbours: false, sortBy: 'recent', source: 'All',
};

export default function ExplorePage() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const { user } = useAuth();
  const [activities, setActivities] = useState<Activity[]>([]);
  const [, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [view, setView] = useState<'map' | 'list'>('map');
  const [showFilters, setShowFilters] = useState(false);
  const [filters, setFilters] = useState<FilterState>({
    ...defaultFilters,
    sortBy: (searchParams.get('sortBy') as any) || 'recent',
  });
  const [selectedActivity, setSelectedActivity] = useState<Activity | null>(null);
  const [showDetail, setShowDetail] = useState(false);
  const [interestedIds, setInterestedIds] = useState<Set<string>>(new Set());
  const [showCycling, setShowCycling] = useState(false);
  const [showSportsSG, setShowSportsSG] = useState(false);
  const [clusterFilter, setClusterFilter] = useState<Activity[] | null>(null);
  const [userLocation, setUserLocation] = useState<{ lat: number; lng: number } | null>(null);
  const [locationError, setLocationError] = useState<string | null>(null);

  const search = searchParams.get('search') || '';

  // Load user's existing interests on mount so the panel shows correct state on revisit
  useEffect(() => {
    activityService.getMyInterests().then(interests => {
      setInterestedIds(new Set(interests.map(a => a.id)));
    }).catch(() => {});
  }, []);

  // Restore location beacon on refresh if permission already granted
  useEffect(() => {
    if (!navigator.geolocation) return;
    navigator.permissions.query({ name: 'geolocation' }).then(result => {
      if (result.state === 'granted') {
        navigator.geolocation.getCurrentPosition(
          pos => setUserLocation({ lat: pos.coords.latitude, lng: pos.coords.longitude }),
          () => {}
        );
      }
    }).catch(() => {});
  }, []);

  const handleFiltersChange = (newFilters: FilterState) => {
    if (newFilters.radiusKm !== 'All' && !userLocation) {
      setLocationError(null);
      navigator.geolocation.getCurrentPosition(
        pos => {
          setUserLocation({ lat: pos.coords.latitude, lng: pos.coords.longitude });
          setLocationError(null);
        },
        () => {
          setLocationError('Location access denied. Distance filter requires your location.');
          setFilters({ ...newFilters, radiusKm: 'All' });
          return;
        }
      );
    }
    if (newFilters.radiusKm === 'All') setLocationError(null);
    setFilters(newFilters);
  };

  const fetchActivities = useCallback(async () => {
    setLoading(true);
    try {
      const params: any = { sortBy: filters.sortBy };
      if (filters.category !== 'All') params.category = filters.category.toUpperCase();
      if (filters.planningArea !== 'All') params.planningArea = filters.planningArea;
      if (filters.radiusKm !== 'All' && userLocation) {
        params.radiusKm = parseFloat(filters.radiusKm);
        params.latitude = userLocation.lat;
        params.longitude = userLocation.lng;
      }
      if (filters.hasInterestedNeighbours) params.hasInterestedNeighbours = true;
      if (filters.source !== 'All') params.source = filters.source;
      const res = await activityService.browse(params);
      let list = res.activities;
      if (search) list = list.filter(a => a.title.toLowerCase().includes(search.toLowerCase()));
      setActivities(list);
      setTotal(res.total);
    } finally { setLoading(false); }
  }, [filters, search, userLocation]);

  useEffect(() => { fetchActivities(); }, [fetchActivities]);

  const handleToggleInterest = async (activity: Activity) => {
    if (activity.organiserId === String(user?.id)) return;
    const wasInterested = interestedIds.has(activity.id) || !!activity.isInterested;
    const delta = wasInterested ? -1 : 1;
    const updateCount = (a: Activity) =>
      a.id === activity.id ? { ...a, currentParticipants: Math.max(0, a.currentParticipants + delta) } : a;
    // Optimistic update
    setInterestedIds(s => { const n = new Set(s); wasInterested ? n.delete(activity.id) : n.add(activity.id); return n; });
    setActivities(list => list.map(updateCount));
    setSelectedActivity(prev => prev?.id === activity.id ? updateCount(prev) : prev);
    try {
      if (wasInterested) {
        await connectionService.withdrawInterest(activity.id);
      } else {
        await connectionService.expressInterest(activity.id);
      }
    } catch (err: any) {
      // Revert on failure
      setInterestedIds(s => { const n = new Set(s); wasInterested ? n.add(activity.id) : n.delete(activity.id); return n; });
      setActivities(list => list.map(a => a.id === activity.id ? { ...a, currentParticipants: Math.max(0, a.currentParticipants - delta) } : a));
      setSelectedActivity(prev => prev?.id === activity.id ? { ...prev, currentParticipants: Math.max(0, prev.currentParticipants - delta) } : prev);
      if (!err.response?.status) console.error(err);
    }
  };

  const handleMapSelect = (activity: Activity) => {
    setSelectedActivity(activity);
    setShowDetail(true);
  };

  const handleClusterClick = (clusterActivities: Activity[]) => {
    setClusterFilter(clusterActivities);
    setView('list');
  };

  return (
    <div className="h-[calc(100vh-4rem)] flex overflow-hidden">
      {/* Left sidebar */}
      <div className="w-[380px] min-w-[320px] bg-white border-r flex flex-col">
        <div className="p-4 border-b space-y-3">
          <div className="flex gap-2">
            {(['map','list'] as const).map(v => (
              <button key={v} onClick={() => setView(v)}
                className={`flex-1 flex items-center justify-center gap-2 py-2 px-3 rounded-lg transition-colors text-sm font-medium ${
                  view === v ? 'bg-[#5661f6] text-white' : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                }`}>
                {v === 'map' ? <MapIcon className="h-4 w-4" /> : <List className="h-4 w-4" />}
                {v.charAt(0).toUpperCase() + v.slice(1)}
              </button>
            ))}
          </div>
          <FilterPanel filters={filters} onChange={handleFiltersChange} show={showFilters}
            onToggle={() => setShowFilters(s => !s)} resultCount={activities.length} />
          {locationError && (
            <p className="text-xs text-red-500 -mt-1">{locationError}</p>
          )}
        </div>

        <div className="flex-1 overflow-y-auto p-3 space-y-3">
          {loading ? (
            <div className="flex justify-center py-10">
              <div className="w-7 h-7 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" />
            </div>
          ) : activities.length === 0 ? (
            <div className="text-center py-12 text-gray-400 text-sm">No activities found</div>
          ) : activities.map(activity => (
            <div key={activity.id}
              onMouseEnter={() => setSelectedActivity(activity)}
              className={`rounded-xl border overflow-hidden transition-all cursor-pointer ${
                selectedActivity?.id === activity.id ? 'ring-2 ring-[#5661f6] shadow-md' : 'hover:shadow-sm'
              }`}
              onClick={() => { setSelectedActivity(activity); setShowDetail(true); }}
            >
              <div className="h-36 overflow-hidden relative bg-gray-100">
                <img src={activity.imageUrl} alt={activity.title} className="w-full h-full object-cover"
                  onError={e => { (e.target as HTMLImageElement).src = getActivityFallback(activity); }} />
                <span className={`absolute top-2 left-2 px-2 py-0.5 rounded-full text-xs font-medium bg-white/90 text-gray-700`}>
                  {activity.category}
                </span>
              </div>
              <div className="p-3 space-y-1">
                <p className="font-semibold text-[14px] line-clamp-2 leading-snug">{activity.title}</p>
                <p className="text-xs text-gray-500">📅 {new Date(activity.date).toLocaleDateString('en-SG', { day: 'numeric', month: 'short', timeZone: 'Asia/Singapore' })}</p>
                <p className="text-xs text-gray-500">📍 {activity.neighbourhood}</p>
                <p className="text-xs text-gray-500">👥 {activity.currentParticipants}/{activity.maxParticipants}</p>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Main content */}
      <div className="flex-1 overflow-hidden relative">
        {view === 'map' ? (
          <>
            <ActivityMap activities={activities} selectedActivity={selectedActivity}
              onSelectActivity={handleMapSelect} onViewDetails={a => navigate(`/activities/${a.id}`)}
              onClusterClick={handleClusterClick} onOnlineClick={handleClusterClick}
              showCycling={showCycling} showSportsSG={showSportsSG} userLocation={userLocation} />
            <div className="absolute top-3 right-3 z-[1000] flex flex-col gap-2">
              <button
                onClick={() => setShowCycling(s => !s)}
                title="Toggle cycling routes"
                className={`flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-semibold shadow-md border transition-colors ${
                  showCycling
                    ? 'bg-green-600 text-white border-green-700'
                    : 'bg-white text-gray-700 border-gray-200 hover:bg-gray-50'
                }`}
              >
                <Bike className="h-3.5 w-3.5" />
                Cycling Routes
              </button>
              <button
                onClick={() => setShowSportsSG(s => !s)}
                title="Toggle SportsSG facilities"
                className={`flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-semibold shadow-md border transition-colors ${
                  showSportsSG
                    ? 'bg-red-600 text-white border-red-700'
                    : 'bg-white text-gray-700 border-gray-200 hover:bg-gray-50'
                }`}
              >
                <img src="/activesg-logo.png" className="h-3.5 w-3.5 object-contain" alt="" />
                SportsSG Facilities
              </button>
            </div>
          </>
        ) : (
          <div className="h-full overflow-y-auto p-6 bg-[#f5f5f7]">
            {clusterFilter && (
              <div className="mb-4 flex items-center gap-3 bg-[#5661f6]/10 border border-[#5661f6]/20 rounded-xl px-4 py-3">
                <span className="text-sm text-[#5661f6] font-medium">Showing {clusterFilter.length} events at this location</span>
                <button onClick={() => setClusterFilter(null)} className="ml-auto text-xs text-gray-500 hover:text-gray-700 underline">Clear</button>
              </div>
            )}
            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
              {(clusterFilter || activities).map((activity, i) => (
                <motion.div key={activity.id} initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: i * 0.03 }}>
                  <ActivityCard activity={activity}
                    onSelect={() => navigate(`/activities/${activity.id}`)}
                    isSelected={selectedActivity?.id === activity.id}
                    isInterested={interestedIds.has(activity.id) || !!activity.isInterested}
                    onToggleInterest={e => { e.stopPropagation(); handleToggleInterest(activity); }}
                    isOrganiser={activity.organiserId === String(user?.id)}
                  />
                </motion.div>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* Detail panel modal */}
      {showDetail && selectedActivity && (
        <ActivityDetailPanel activity={selectedActivity}
          isInterested={interestedIds.has(selectedActivity.id) || !!selectedActivity.isInterested}
          onToggleInterest={() => handleToggleInterest(selectedActivity)}
          onClose={() => setShowDetail(false)}
          onViewFull={() => navigate(`/activities/${selectedActivity.id}`)}
          isOrganiser={selectedActivity.organiserId === String(user?.id)}
        />
      )}
    </div>
  );
}
