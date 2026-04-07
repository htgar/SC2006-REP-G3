import { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { ArrowLeft, Eye, Users, MessageSquare } from 'lucide-react';
import { analyticsService, activityService } from '../services';
import { Activity } from '../types';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, LineChart, Line } from 'recharts';
import { motion } from 'motion/react';

function MetricCard({ icon: Icon, label, value, color }: any) {
  return (
    <motion.div initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }}
      className="bg-white rounded-2xl p-5 flex items-center justify-between">
      <div>
        <p className="text-sm text-gray-500">{label}</p>
        <p className="text-3xl font-bold mt-1">{value}</p>
      </div>
      <div className={`w-12 h-12 rounded-full flex items-center justify-center ${color}`}>
        <Icon className="h-6 w-6" />
      </div>
    </motion.div>
  );
}

export default function AnalyticsDashboardPage() {
  const navigate = useNavigate();
  const { activityId } = useParams<{ activityId?: string }>();
  const [summary, setSummary] = useState<any[]>([]);
  const [detail, setDetail] = useState<any | null>(null);
  const [activities, setActivities] = useState<Activity[]>([]);
  const [selected, setSelected] = useState<string>(activityId || '');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([
      analyticsService.getOrganiserSummary(),
      activityService.getMyActivities(),
    ]).then(([s, acts]) => {
      setSummary(s || []); setActivities(acts || []);
      if (!selected && s?.length > 0) setSelected(String(s[0].activityId));
    }).finally(() => setLoading(false));
  }, []);

  useEffect(() => {
    if (!selected) return;
    analyticsService.getActivityAnalytics(selected).then(setDetail).catch(() => setDetail(null));
  }, [selected]);

  if (loading) return <div className="flex justify-center items-center h-64"><div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>;

  const totals = summary.reduce((acc, a) => ({
    views: acc.views + (a.totalViews || 0),
    interested: acc.interested + (a.interestedCount || 0),
    connections: acc.connections + (a.connectionsFormed || 0),
  }), { views: 0, interested: 0, connections: 0 });

  const geoData = detail?.geographicDistribution
    ? Object.entries(detail.geographicDistribution).map(([name, count]) => ({ name, count }))
    : [];

  const trendData = detail?.viewTrend?.map((t: any) => ({
    date: new Date(t.periodStart).toLocaleDateString('en-SG', { month: 'short', day: 'numeric', timeZone: 'Asia/Singapore' }),
    views: t.viewCount,
  })) || [];

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-5xl mx-auto p-4 md:p-6 space-y-6">
        <div className="flex items-center gap-4">
          <button onClick={() => navigate('/activity')} className="flex items-center gap-1.5 text-sm text-gray-600 hover:text-gray-900">
            <ArrowLeft className="h-4 w-4" /> Back
          </button>
          <div>
            <h1 className="text-2xl font-bold">Organiser Analytics</h1>
            <p className="text-sm text-gray-500 mt-0.5">Insights about your activities</p>
          </div>
        </div>

        {/* Overall metrics */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <MetricCard icon={Eye} label="Total Views" value={totals.views} color="bg-blue-100 text-blue-600" />
          <MetricCard icon={Users} label="Total Interested" value={totals.interested} color="bg-green-100 text-green-600" />
          <MetricCard icon={MessageSquare} label="Connections Formed" value={totals.connections} color="bg-purple-100 text-purple-600" />
        </div>

        {/* Activity selector */}
        {activities.length > 0 && (
          <div className="bg-white rounded-2xl p-5">
            <h2 className="font-semibold mb-3">Activity Performance</h2>
            <select value={selected} onChange={e => setSelected(e.target.value)}
              className="w-full h-10 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20 mb-5">
              {activities.map(a => <option key={a.id} value={a.id}>{a.title}</option>)}
            </select>

            {detail && (
              <div className="space-y-6">
                <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
                  {[
                    { label: 'Views', value: detail.totalViews },
                    { label: 'Interested', value: detail.interestedCount },
                    { label: 'Groups Formed', value: detail.connectionsFormed },
                    { label: 'Areas Reached', value: Object.keys(detail.geographicDistribution || {}).length },
                  ].map(m => (
                    <div key={m.label} className="bg-gray-50 rounded-xl p-4 text-center">
                      <p className="text-xs text-gray-500">{m.label}</p>
                      <p className="text-2xl font-bold text-[#5661f6] mt-1">{m.value}</p>
                    </div>
                  ))}
                </div>

                {trendData.length > 0 && (
                  <div>
                    <h3 className="text-sm font-semibold mb-3 text-gray-600">View Trend (Last 30 days)</h3>
                    <ResponsiveContainer width="100%" height={180}>
                      <LineChart data={trendData}>
                        <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
                        <XAxis dataKey="date" tick={{ fontSize: 11 }} />
                        <YAxis tick={{ fontSize: 11 }} />
                        <Tooltip />
                        <Line type="monotone" dataKey="views" stroke="#5661f6" strokeWidth={2} dot={false} />
                      </LineChart>
                    </ResponsiveContainer>
                  </div>
                )}

                {geoData.length > 0 && (
                  <div>
                    <h3 className="text-sm font-semibold mb-3 text-gray-600">Geographic Distribution</h3>
                    <ResponsiveContainer width="100%" height={200}>
                      <BarChart data={geoData.slice(0, 8)}>
                        <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
                        <XAxis dataKey="name" tick={{ fontSize: 10 }} />
                        <YAxis tick={{ fontSize: 11 }} />
                        <Tooltip />
                        <Bar dataKey="count" fill="#5661f6" radius={[4, 4, 0, 0]} />
                      </BarChart>
                    </ResponsiveContainer>
                  </div>
                )}
              </div>
            )}
          </div>
        )}

        {summary.length > 0 && (
          <div className="bg-white rounded-2xl p-5">
            <h2 className="font-semibold mb-4">All Activities Summary</h2>
            <div className="space-y-3">
              {summary.map((a: any) => (
                <div key={a.activityId} onClick={() => setSelected(String(a.activityId))}
                  className={`flex items-center justify-between p-3 rounded-xl cursor-pointer transition-all ${
                    String(selected) === String(a.activityId) ? 'bg-[#5661f6]/10 border border-[#5661f6]/20' : 'hover:bg-gray-50'
                  }`}>
                  <p className="font-medium text-sm">{a.activityTitle}</p>
                  <div className="flex gap-4 text-xs text-gray-500">
                    <span>👁 {a.totalViews}</span>
                    <span>⭐ {a.interestedCount}</span>
                    <span>🤝 {a.connectionsFormed}</span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
