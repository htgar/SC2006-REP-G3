import { useState, useEffect, useCallback } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { MapIcon, List, Bike, CloudSun } from 'lucide-react';
import { activityService, connectionService } from '../services';
import { Activity } from '../types';
import { ActivityCard } from '../components/activities/ActivityCard';
import { ActivityMap } from '../components/activities/ActivityMap';
import { FilterPanel, FilterState } from '../components/activities/FilterPanel';
import { motion } from 'motion/react';
import { ActivityDetailPanel } from './ActivityDetailPage';

const WEATHER_ICONS: Record<string, string> = {
  'Fair': '☀️', 'Fair (Day)': '☀️', 'Fair (Night)': '🌙', 'Fair and Warm': '🌤️',
  'Partly Cloudy': '⛅', 'Partly Cloudy (Day)': '⛅', 'Partly Cloudy (Night)': '🌙',
  'Cloudy': '☁️', 'Hazy': '🌫️', 'Slightly Hazy': '🌫️', 'Windy': '💨',
  'Mist': '🌫️', 'Fog': '🌁', 'Light Rain': '🌦️', 'Moderate Rain': '🌧️',
  'Heavy Rain': '🌧️', 'Passing Showers': '🌦️', 'Light Showers': '🌦️',
  'Showers': '🌧️', 'Heavy Showers': '🌧️', 'Thundery Showers': '⛈️',
  'Heavy Thundery Showers': '⛈️', 'Heavy Thundery Showers with Gusty Winds': '⛈️',
};

const defaultFilters: FilterState = {
  category: 'All', planningArea: 'All', radiusKm: 'All',
  hasInterestedNeighbours: false, sortBy: 'recent',
};

export default function ExplorePage() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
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
  const [showWeather, setShowWeather] = useState(false);
  const [weather, setWeather] = useState<any>(null);
  const [uvIndex, setUvIndex] = useState<number | null>(null);
  const [psiRegions, setPsiRegions] = useState<Record<string, number> | null>(null);

  const search = searchParams.get('search') || '';

  const fetchActivities = useCallback(async () => {
    setLoading(true);
    try {
      const params: any = { limit: 100, sortBy: filters.sortBy };
      if (filters.category !== 'All') params.category = filters.category.toUpperCase();
      if (filters.planningArea !== 'All') params.planningArea = filters.planningArea;
      if (filters.radiusKm !== 'All') params.radiusKm = parseFloat(filters.radiusKm);
      if (filters.hasInterestedNeighbours) params.hasInterestedNeighbours = true;
      const res = await activityService.browse(params);
      let list = res.activities;
      if (search) list = list.filter(a => a.title.toLowerCase().includes(search.toLowerCase()));
      setActivities(list);
      setTotal(res.total);
    } finally { setLoading(false); }
  }, [filters, search]);

  useEffect(() => { fetchActivities(); }, [fetchActivities]);

  useEffect(() => {
    fetch('/api/map-layers/weather')
      .then(r => r.json()).then(d => { if (d) setWeather(d); }).catch(() => {});
    fetch('/api/map-layers/uv')
      .then(r => r.json()).then(d => { if (d?.value != null) setUvIndex(d.value); }).catch(() => {});
    fetch('/api/map-layers/psi')
      .then(r => r.json()).then(d => { if (d?.regions) setPsiRegions(d.regions); }).catch(() => {});
  }, []);

  const handleToggleInterest = async (activity: Activity) => {
    try {
      if (interestedIds.has(activity.id)) {
        await connectionService.withdrawInterest(activity.id);
        setInterestedIds(s => { const n = new Set(s); n.delete(activity.id); return n; });
      } else {
        await connectionService.expressInterest(activity.id);
        setInterestedIds(s => new Set([...s, activity.id]));
      }
    } catch (err: any) {
      if (!err.response?.status) console.error(err);
    }
  };

  const handleMapSelect = (activity: Activity) => {
    setSelectedActivity(activity);
    setShowDetail(true);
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
          <FilterPanel filters={filters} onChange={setFilters} show={showFilters}
            onToggle={() => setShowFilters(s => !s)} resultCount={activities.length} />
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
                  onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800'; }} />
                <span className={`absolute top-2 left-2 px-2 py-0.5 rounded-full text-xs font-medium bg-white/90 text-gray-700`}>
                  {activity.category}
                </span>
              </div>
              <div className="p-3 space-y-1">
                <p className="font-semibold text-[14px] line-clamp-2 leading-snug">{activity.title}</p>
                <p className="text-xs text-gray-500">📅 {new Date(activity.date).toLocaleDateString('en-SG', { day: 'numeric', month: 'short' })}</p>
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
              showCycling={showCycling} showSportsSG={showSportsSG} />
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
              <button
                onClick={() => setShowWeather(s => !s)}
                title="24-hour weather forecast"
                className={`flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-semibold shadow-md border transition-colors ${
                  showWeather
                    ? 'bg-sky-500 text-white border-sky-600'
                    : 'bg-white text-gray-700 border-gray-200 hover:bg-gray-50'
                }`}
              >
                <CloudSun className="h-3.5 w-3.5" />
                Weather
              </button>
            </div>

            {/* Weather popup */}
            {showWeather && (
              <div className="absolute top-3 right-40 z-[1000] bg-white rounded-2xl shadow-xl border border-gray-100 w-72 overflow-hidden">
                <div className="bg-sky-500 px-4 py-3 text-white">
                  <p className="font-semibold text-sm">24-Hour Forecast</p>
                  {weather?.general?.validPeriod?.text && (
                    <p className="text-xs text-sky-100 mt-0.5">{weather.general.validPeriod.text}</p>
                  )}
                </div>
                {!weather ? (
                  <div className="p-4 text-sm text-gray-400 text-center">Loading forecast…</div>
                ) : (
                  <div className="p-4 space-y-3">
                    {/* Overall */}
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-2">
                        <span className="text-2xl">{WEATHER_ICONS[weather.general?.forecast?.text] || '🌤️'}</span>
                        <span className="text-sm font-medium text-gray-800">{weather.general?.forecast?.text}</span>
                      </div>
                      <span className="text-sm font-semibold text-sky-600">
                        {weather.general?.temperature?.low}° – {weather.general?.temperature?.high}°C
                      </span>
                    </div>
                    <div className="flex gap-3 text-xs text-gray-500">
                      <span>💧 {weather.general?.relativeHumidity?.low}–{weather.general?.relativeHumidity?.high}%</span>
                      <span>💨 {weather.general?.wind?.direction} {weather.general?.wind?.speed?.low}–{weather.general?.wind?.speed?.high} km/h</span>
                    </div>
                    {psiRegions && (
                      <div>
                        <p className="text-xs text-gray-500 mb-1">🌫️ PSI (24-hr)</p>
                        <div className="flex flex-wrap gap-1.5">
                          {(['north','south','east','west','central'] as const).map(region => {
                            const val = psiRegions[region];
                            if (val == null) return null;
                            const color =
                              val <= 50  ? 'bg-green-100 text-green-700' :
                              val <= 100 ? 'bg-yellow-100 text-yellow-700' :
                              val <= 200 ? 'bg-orange-100 text-orange-700' :
                              val <= 300 ? 'bg-red-100 text-red-700' :
                                           'bg-purple-100 text-purple-700';
                            return (
                              <span key={region} className={`text-xs font-semibold px-2 py-0.5 rounded-full capitalize ${color}`}>
                                {region[0].toUpperCase()}: {val}
                              </span>
                            );
                          })}
                        </div>
                      </div>
                    )}
                    {uvIndex !== null && (() => {
                      const [label, color] =
                        uvIndex <= 2 ? ['Low', 'bg-green-100 text-green-700'] :
                        uvIndex <= 5 ? ['Moderate', 'bg-yellow-100 text-yellow-700'] :
                        uvIndex <= 7 ? ['High', 'bg-orange-100 text-orange-700'] :
                        uvIndex <= 10 ? ['Very High', 'bg-red-100 text-red-700'] :
                                        ['Extreme', 'bg-purple-100 text-purple-700'];
                      return (
                        <div className="flex items-center justify-between">
                          <span className="text-xs text-gray-500">☀️ UV Index</span>
                          <span className={`text-xs font-semibold px-2 py-0.5 rounded-full ${color}`}>
                            {uvIndex} · {label}
                          </span>
                        </div>
                      );
                    })()}
                    {/* Time periods */}
                    {weather.periods?.length > 0 && (
                      <>
                        <hr />
                        <div className="space-y-2">
                          {weather.periods.map((p: any, i: number) => (
                            <div key={i} className="flex items-center justify-between">
                              <span className="text-xs text-gray-500 w-28 flex-shrink-0">{p.timePeriod?.text}</span>
                              <div className="flex gap-1.5 flex-wrap justify-end">
                                {(['north','south','east','west','central'] as const).map(region => (
                                  p.regions?.[region]?.text && (
                                    <span key={region} className="text-xs bg-sky-50 text-sky-700 px-1.5 py-0.5 rounded-full capitalize">
                                      {region[0].toUpperCase()}: {WEATHER_ICONS[p.regions[region].text] || '🌤️'}
                                    </span>
                                  )
                                ))}
                              </div>
                            </div>
                          ))}
                        </div>
                      </>
                    )}
                    <p className="text-xs text-gray-400 text-right">Source: data.gov.sg / NEA</p>
                  </div>
                )}
              </div>
            )}
          </>
        ) : (
          <div className="h-full overflow-y-auto p-6 bg-[#f5f5f7]">
            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
              {activities.map((activity, i) => (
                <motion.div key={activity.id} initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: i * 0.03 }}>
                  <ActivityCard activity={activity}
                    onSelect={() => navigate(`/activities/${activity.id}`)}
                    isSelected={selectedActivity?.id === activity.id}
                    isInterested={interestedIds.has(activity.id) || !!activity.isInterested}
                    onToggleInterest={e => { e.stopPropagation(); handleToggleInterest(activity); }}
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
        />
      )}
    </div>
  );
}
