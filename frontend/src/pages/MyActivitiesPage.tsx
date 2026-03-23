import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Calendar, ArrowRight, Users, TrendingUp, Plus } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { activityService } from '../services';
import { Activity } from '../types';

function EventCard({ activity, onClick, badge }: { activity: Activity; onClick: () => void; badge?: string }) {
  return (
    <div onClick={onClick} className="bg-white rounded-2xl overflow-hidden shadow-sm hover:shadow-md transition-all cursor-pointer flex">
      <div className="w-28 h-28 overflow-hidden flex-shrink-0">
        <img src={activity.imageUrl} alt={activity.title} className="w-full h-full object-cover"
          onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=400'; }} />
      </div>
      <div className="flex-1 p-4 min-w-0">
        <div className="flex items-start justify-between gap-2">
          <p className="font-semibold text-sm line-clamp-2 flex-1">{activity.title}</p>
          {badge && <span className="text-xs px-2 py-0.5 bg-orange-100 text-orange-700 rounded-full flex-shrink-0">{badge}</span>}
        </div>
        <p className="text-xs text-gray-500 mt-1">📅 {new Date(activity.date).toLocaleDateString('en-SG', { day: 'numeric', month: 'short', year: 'numeric' })}</p>
        <p className="text-xs text-gray-500">📍 {activity.neighbourhood}</p>
        <p className="text-xs text-gray-500">👥 {activity.currentParticipants}/{activity.maxParticipants} going</p>
      </div>
    </div>
  );
}

export default function MyActivitiesPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const [myActivities, setMyActivities] = useState<Activity[]>([]);
  const [interestedActivities, setInterestedActivities] = useState<Activity[]>([]);
  const [loading, setLoading] = useState(true);
  const [view, setView] = useState<'participant' | 'organiser'>(user?.isOrganiser ? 'organiser' : 'participant');

  useEffect(() => {
    Promise.all([
      user?.isOrganiser ? activityService.getMyActivities().catch(() => []) : Promise.resolve([]),
      activityService.browse({ hasInterestedNeighbours: false }).then(r =>
        r.activities.filter(a => a.isInterested)).catch(() => []),
    ]).then(([mine, interested]) => {
      setMyActivities(mine);
      setInterestedActivities(interested);
    }).finally(() => setLoading(false));
  }, [user]);

  const now = new Date();
  const upcoming = interestedActivities.filter(a => new Date(a.date) >= now);
  const past = interestedActivities.filter(a => new Date(a.date) < now);

  if (loading) return <div className="flex justify-center items-center h-64"><div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>;

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-4xl mx-auto p-4 md:p-6 space-y-6">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold">My Activities</h1>
            <p className="text-sm text-gray-500 mt-0.5">Manage your events and bookings</p>
          </div>
          {user?.isOrganiser && (
            <button onClick={() => navigate('/activity/create')}
              className="flex items-center gap-2 px-4 py-2 bg-[#5661f6] text-white rounded-xl text-sm font-medium hover:bg-[#4551e6] transition-colors">
              <Plus className="h-4 w-4" /> Create Activity
            </button>
          )}
        </div>

        {user?.isOrganiser && (
          <div className="flex gap-3">
            {(['participant','organiser'] as const).map(v => (
              <button key={v} onClick={() => setView(v)}
                className={`flex-1 flex items-center justify-center gap-2 py-3 rounded-2xl text-sm font-medium border-2 transition-all ${
                  view === v ? 'border-[#5661f6] bg-white text-[#5661f6] shadow-sm' : 'border-transparent bg-white text-gray-600'
                }`}>
                {v === 'participant' ? <Users className="h-4 w-4" /> : <TrendingUp className="h-4 w-4" />}
                {v === 'participant' ? "Activities I've Joined" : "Activities I Organise"}
              </button>
            ))}
          </div>
        )}

        {view === 'participant' && (
          <div className="space-y-6">
            <section>
              <h2 className="text-lg font-semibold mb-3">Upcoming ({upcoming.length})</h2>
              {upcoming.length === 0 ? (
                <div className="bg-white rounded-2xl p-8 text-center">
                  <Calendar className="h-10 w-10 text-gray-200 mx-auto mb-3" />
                  <p className="text-gray-500 text-sm mb-3">No upcoming events</p>
                  <button onClick={() => navigate('/explore')} className="text-[#5661f6] text-sm hover:underline">Explore activities</button>
                </div>
              ) : (
                <div className="space-y-3">
                  {upcoming.map(a => <EventCard key={a.id} activity={a} onClick={() => navigate(`/activities/${a.id}`)} />)}
                </div>
              )}
            </section>
            {past.length > 0 && (
              <section>
                <h2 className="text-lg font-semibold mb-3 text-gray-400">Past ({past.length})</h2>
                <div className="space-y-3 opacity-60">
                  {past.map(a => <EventCard key={a.id} activity={a} onClick={() => navigate(`/activities/${a.id}`)} badge="Past" />)}
                </div>
              </section>
            )}
          </div>
        )}

        {view === 'organiser' && (
          <div className="space-y-3">
            {myActivities.length === 0 ? (
              <div className="bg-white rounded-2xl p-8 text-center">
                <p className="text-gray-500 text-sm mb-3">No activities organised yet</p>
                <button onClick={() => navigate('/activity/create')} className="text-[#5661f6] text-sm hover:underline">Create your first activity</button>
              </div>
            ) : (
              myActivities.map(a => (
                <div key={a.id} className="flex gap-3">
                  <div className="flex-1">
                    <EventCard activity={a} onClick={() => navigate(`/activities/${a.id}`)}
                      badge={a.status === 'PUBLISHED' ? undefined : a.status} />
                  </div>
                  <div className="flex flex-col gap-2 justify-center">
                    <button onClick={() => navigate(`/activities/${a.id}/edit`)}
                      className="px-3 py-1.5 text-xs border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors">Edit</button>
                    <button onClick={() => navigate('/analytics/' + a.id)}
                      className="px-3 py-1.5 text-xs border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors">Analytics</button>
                  </div>
                </div>
              ))
            )}
          </div>
        )}
      </div>
    </div>
  );
}
