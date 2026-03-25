import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { MapPin, Calendar, Clock, Users } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { activityService } from '../services';
import { Activity } from '../types';

const getCatColor = (cat: string) => ({
  Sports: 'bg-orange-100 text-orange-800', Arts: 'bg-purple-100 text-purple-800',
  Culture: 'bg-pink-100 text-pink-800', Food: 'bg-red-100 text-red-800',
  Wellness: 'bg-teal-100 text-teal-800', Education: 'bg-yellow-100 text-yellow-800',
  Community: 'bg-green-100 text-green-800',
}[cat] || 'bg-gray-100 text-gray-800');

function ActivityCardMini({ activity, onClick }: { activity: Activity; onClick: () => void }) {
  const fmtDate = (d: string) => new Date(d).toLocaleDateString('en-SG', { day: 'numeric', month: 'short', year: 'numeric' });
  const fmtTime = (t: string) => {
    if (!t) return '';
    const [h, m] = t.split(':'); const hr = parseInt(h);
    return `${hr > 12 ? hr - 12 : hr || 12}:${m} ${hr >= 12 ? 'PM' : 'AM'}`;
  };
  return (
    <div onClick={onClick} className="bg-white rounded-2xl overflow-hidden shadow-sm hover:shadow-md transition-shadow cursor-pointer">
      <div className="h-44 overflow-hidden relative">
        <img src={activity.imageUrl} alt={activity.title} className="w-full h-full object-cover"
          onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800'; }} />
        <span className={`absolute top-3 left-3 px-2.5 py-1 rounded-full text-xs font-medium ${getCatColor(activity.category)}`}>
          {activity.category}
        </span>
        {Math.max(activity.maxParticipants - activity.currentParticipants, 0) <= 5 && activity.maxParticipants < 99 && (
          <span className="absolute top-3 right-3 px-2.5 py-1 rounded-full text-xs font-semibold bg-red-500 text-white">
            {Math.max(activity.maxParticipants - activity.currentParticipants, 0)} left
          </span>
        )}
      </div>
      <div className="p-4 space-y-1.5">
        <h3 className="font-semibold text-[16px] line-clamp-2">{activity.title}</h3>
        <div className="flex items-center gap-1.5 text-[13px] text-gray-600">
          <Calendar className="h-3.5 w-3.5" />
          <span>{fmtDate(activity.date)}</span>
          <Clock className="h-3.5 w-3.5 ml-1" />
          <span>{fmtTime(activity.startTime)} – {fmtTime(activity.endTime)}</span>
        </div>
        <div className="flex items-center gap-1.5 text-[13px] text-gray-600">
          <MapPin className="h-3.5 w-3.5" />
          <span className="line-clamp-1">{activity.location}</span>
        </div>
        <div className="flex items-center gap-1.5 text-[13px] text-gray-600">
          <Users className="h-3.5 w-3.5" />
          <span>{activity.currentParticipants}/{activity.maxParticipants} going</span>
        </div>
        <p className="text-xs text-gray-400 pt-1">By {activity.organiserName}</p>
      </div>
    </div>
  );
}

function Section({ title, onSeeAll, children }: { title: string; onSeeAll: () => void; children: React.ReactNode }) {
  return (
    <section>
      <div className="flex items-center justify-between mb-3">
        <h2 className="text-[20px] font-semibold text-[#0c1421]">{title}</h2>
        <button onClick={onSeeAll} className="text-[13px] text-[#5661f6] hover:underline">See all</button>
      </div>
      {children}
    </section>
  );
}

export default function HomePage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const [allActivities, setAllActivities] = useState<Activity[]>([]);
  const [bookedActivities, setBookedActivities] = useState<Activity[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([
      activityService.browse({ limit: 50 }),
      activityService.getMyInterests().catch(() => []),
    ]).then(([res, interests]) => {
      setAllActivities(res.activities);
      const now = new Date();
      setBookedActivities((interests as Activity[]).filter(a => new Date(a.date) >= now));
      setLoading(false);
    }).catch(() => setLoading(false));
  }, []);

  const handleActivityClick = (activity: Activity) =>
    navigate(`/activities/${activity.id}`);

  const bookedEvents = bookedActivities.slice(0, 3);
  const popularEvents = [...allActivities].sort((a, b) => b.currentParticipants - a.currentParticipants).slice(0, 3);
  const upcomingEvents = [...allActivities].sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime()).slice(0, 3);

  if (loading) return (
    <div className="flex items-center justify-center h-64">
      <div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" />
    </div>
  );

  const Grid = ({ items }: { items: Activity[] }) => (
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
      {items.length === 0
        ? <div className="col-span-3 bg-white rounded-2xl p-8 text-center text-gray-400">Nothing here yet</div>
        : items.map(a => <ActivityCardMini key={a.id} activity={a} onClick={() => handleActivityClick(a)} />)
      }
    </div>
  );

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-[1400px] mx-auto p-4 md:p-6 space-y-8">
        <div className="pt-2">
          <h1 className="text-[28px] font-bold text-[#0c1421]">
            Hello {user?.name?.split(' ')[0] || 'there'}!
          </h1>
          <div className="flex items-center gap-1 text-[14px] text-gray-500 mt-1">
            <MapPin className="h-4 w-4" />
            <span>{user?.neighbourhood || 'Singapore'}</span>
          </div>
        </div>

        <Section title="Booked Events" onSeeAll={() => navigate('/activity/participant')}>
          {bookedEvents.length === 0 ? (
            <div className="bg-white rounded-2xl p-8 text-center">
              <p className="text-gray-500 mb-3">No booked events yet. Start exploring!</p>
              <button onClick={() => navigate('/explore')}
                className="px-4 py-2 bg-[#5661f6] text-white rounded-xl text-sm font-medium hover:bg-[#4551e6] transition-colors">
                Explore Activities
              </button>
            </div>
          ) : <Grid items={bookedEvents} />}
        </Section>

        <Section title="Popular Events" onSeeAll={() => navigate('/explore?sortBy=popular')}>
          <Grid items={popularEvents} />
        </Section>

        <Section title="Upcoming Events" onSeeAll={() => navigate('/explore?sortBy=upcoming')}>
          <Grid items={upcomingEvents} />
        </Section>
      </div>
    </div>
  );
}
