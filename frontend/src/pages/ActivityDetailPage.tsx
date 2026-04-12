import { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, Calendar, Clock, MapPin, Users, MessageSquare, Edit, Trash, X, ExternalLink, CloudSun } from 'lucide-react';

const WEATHER_ICONS: Record<string, string> = {
  'Fair': '☀️', 'Fair (Day)': '☀️', 'Fair (Night)': '🌙', 'Fair and Warm': '🌤️',
  'Partly Cloudy': '⛅', 'Partly Cloudy (Day)': '⛅', 'Partly Cloudy (Night)': '🌙',
  'Cloudy': '☁️', 'Hazy': '🌫️', 'Slightly Hazy': '🌫️', 'Windy': '💨',
  'Mist': '🌫️', 'Fog': '🌁', 'Light Rain': '🌦️', 'Moderate Rain': '🌧️',
  'Heavy Rain': '🌧️', 'Passing Showers': '🌦️', 'Light Showers': '🌦️',
  'Showers': '🌧️', 'Heavy Showers': '🌧️', 'Thundery Showers': '⛈️',
  'Heavy Thundery Showers': '⛈️', 'Heavy Thundery Showers with Gusty Winds': '⛈️',
};
import { useAuth } from '../contexts/AuthContext';
import { activityService, connectionService } from '../services';
import { Activity, getActivityFallback } from '../types';
import { motion, AnimatePresence } from 'motion/react';
import { AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent, AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle } from '../components/ui/alert-dialog';

function fmtDate(d: string) { return new Date(d).toLocaleDateString('en-SG', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric', timeZone: 'Asia/Singapore' }); }
function fmtTime(t: string) {
  if (!t) return '';
  const [h, m] = t.split(':'); const hr = parseInt(h);
  return `${hr > 12 ? hr - 12 : hr || 12}:${m} ${hr >= 12 ? 'PM' : 'AM'}`;
}

// Inline mini panel used from ExplorePage
export function ActivityDetailPanel({ activity, isInterested, onToggleInterest, onClose, onViewFull, isOrganiser }: {
  activity: Activity; isInterested: boolean; isOrganiser?: boolean;
  onToggleInterest: () => void; onClose: () => void; onViewFull?: () => void;
}) {
  const navigate = useNavigate();
  return (
    <div className="fixed inset-0 bg-black/50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-2xl max-w-md w-full max-h-[85vh] overflow-y-auto shadow-2xl">
        <div className="relative h-52">
          <img src={activity.imageUrl} alt={activity.title} className="w-full h-full object-cover rounded-t-2xl"
            onError={e => { (e.target as HTMLImageElement).src = getActivityFallback(activity); }} />
          <button onClick={onClose} className="absolute top-3 right-3 p-1.5 bg-white rounded-full shadow">
            <X className="h-4 w-4" />
          </button>
        </div>
        <div className="p-5 space-y-4">
          <span className="text-xs font-medium text-[#5661f6] bg-[#5661f6]/10 px-2.5 py-1 rounded-full">{activity.category}</span>
          <h2 className="text-xl font-bold">{activity.title}</h2>
          <div className="space-y-2 text-sm text-gray-600">
            <div className="flex gap-2"><Calendar className="h-4 w-4 mt-0.5 flex-shrink-0 text-[#5661f6]" /><span>{fmtDate(activity.date)}</span></div>
            <div className="flex gap-2"><Clock className="h-4 w-4 mt-0.5 flex-shrink-0 text-[#5661f6]" /><span>{activity.startTime ? `${fmtTime(activity.startTime)} – ${fmtTime(activity.endTime)}` : 'Visit official website for more details'}</span></div>
            <div className="flex gap-2"><MapPin className="h-4 w-4 mt-0.5 flex-shrink-0 text-[#5661f6]" /><span>{activity.location}</span></div>
            <div className="flex gap-2"><Users className="h-4 w-4 mt-0.5 flex-shrink-0 text-[#5661f6]" /><span>{activity.currentParticipants}/{activity.maxParticipants} going</span></div>
          </div>
          <p className="text-sm text-gray-700 line-clamp-3">{activity.description}</p>
          <div className="flex gap-3">
            {isOrganiser ? (
              <button disabled className="flex-1 py-2.5 rounded-xl text-sm font-medium bg-[#5661f6]/10 text-[#5661f6]">
                You're Hosting
              </button>
            ) : (
              <button onClick={onToggleInterest}
                className={`flex-1 py-2.5 rounded-xl text-sm font-medium transition-all ${
                  isInterested ? 'bg-green-500 text-white' : 'bg-[#5661f6] text-white hover:bg-[#4551e6]'
                }`}>
                {isInterested ? '✓ Interested' : "I'm Interested"}
              </button>
            )}
            <button onClick={onViewFull || (() => navigate(`/activities/${activity.id}`))}
              className="flex-1 py-2.5 rounded-xl text-sm font-medium border border-[#5661f6] text-[#5661f6] hover:bg-[#5661f6]/5 transition-all">
              View Details
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}

export default function ActivityDetailPage() {
  const { activityId } = useParams<{ activityId: string }>();
  const navigate = useNavigate();
  const { user } = useAuth();
  const [activity, setActivity] = useState<Activity | null>(null);
  const [isInterested, setIsInterested] = useState(false);
  const [neighbours, setNeighbours] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [showDeleteDialog, setShowDeleteDialog] = useState(false);
  const [sendingRequest, setSendingRequest] = useState(false);
  const [participants, setParticipants] = useState<any[]>([]);
  const [messagingParticipant, setMessagingParticipant] = useState<string | null>(null);
  const [weather, setWeather] = useState<any>(null);
  const [uvIndex, setUvIndex] = useState<number | null>(null);
  const [psiRegions, setPsiRegions] = useState<Record<string, number> | null>(null);

  useEffect(() => {
    fetch('/api/map-layers/weather')
      .then(r => r.json()).then(d => { if (d) setWeather(d); }).catch(() => {});
    fetch('/api/map-layers/uv')
      .then(r => r.json()).then(d => { if (d?.value != null) setUvIndex(d.value); }).catch(() => {});
    fetch('/api/map-layers/psi')
      .then(r => r.json()).then(d => { if (d?.regions) setPsiRegions(d.regions); }).catch(() => {});
  }, []);

  useEffect(() => {
    if (!activityId) return;
    Promise.all([
      activityService.getById(activityId),
      user ? connectionService.checkInterest(activityId) : Promise.resolve(false),
    ]).then(([act, interested]) => {
      setActivity(act);
      setIsInterested(interested);
      if (interested) connectionService.findNeighbours(activityId).then(setNeighbours).catch(() => {});
      // Load participants for organiser view
      if (user && String(act.organiserId) === String(user.id)) {
        connectionService.getActivityParticipants(activityId).then(setParticipants).catch(() => {});
      }
    }).finally(() => setLoading(false));
  }, [activityId, user]);

  const handleToggleInterest = async () => {
    if (!activityId) return;
    try {
      if (isInterested) {
        await connectionService.withdrawInterest(activityId);
        setIsInterested(false);
        setNeighbours([]);
      } else {
        await connectionService.expressInterest(activityId);
        setIsInterested(true);
        setActivity(a => a ? { ...a, currentParticipants: a.currentParticipants + 1 } : a);
        connectionService.findNeighbours(activityId).then(setNeighbours).catch(() => {});
      }
    } catch (err: any) { console.error(err); }
  };

  const handleSendRequest = async (neighbourId: string) => {
    if (!activityId) return;
    setSendingRequest(true);
    try {
      const req = await connectionService.sendRequest(neighbourId, activityId, `Hey! I'm interested in "${activity?.title}". Want to join together?`);
      setNeighbours(ns => ns.map(n => String(n.participantId) === String(neighbourId) ? { ...n, requestStatus: 'PENDING', requestId: req.id } : n));
    } catch { /* silently handle if already sent */ } finally { setSendingRequest(false); }
  };

  const handleCancelRequest = async (requestId: string, neighbourId: string) => {
    try {
      await connectionService.cancelRequest(requestId);
      setNeighbours(ns => ns.map(n => String(n.participantId) === String(neighbourId) ? { ...n, requestStatus: null, requestId: null } : n));
    } catch (err: any) { console.error(err); }
  };

  const handleAcceptRequest = async (requestId: string, participantId: string) => {
    try {
      const result = await connectionService.acceptRequest(requestId);
      setNeighbours(ns => ns.map(n => String(n.participantId) === String(participantId)
        ? { ...n, requestStatus: 'ACCEPTED', connectionId: result.connection?.id }
        : n));
      if (result?.connection?.id) navigate(`/messages/${result.connection.id}`);
    } catch (err: any) { console.error(err); }
  };

  const handleMessageParticipant = async (participantId: string) => {
    if (!activityId) return;
    setMessagingParticipant(participantId);
    try {
      const { connectionId } = await connectionService.startDirectChat(participantId, activityId);
      navigate(`/messages/${connectionId}`);
    } catch (err) { console.error(err); } finally { setMessagingParticipant(null); }
  };

  const handleDelete = async () => {
    if (!activityId) return;
    await activityService.delete(activityId);
    navigate('/activity');
  };

  if (loading) return (
    <div className="flex items-center justify-center h-64">
      <div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" />
    </div>
  );

  if (!activity) return (
    <div className="flex items-center justify-center h-64 flex-col gap-4">
      <p className="text-gray-500">Activity not found</p>
      <button onClick={() => navigate('/home')} className="px-4 py-2 bg-[#5661f6] text-white rounded-xl text-sm">Go Home</button>
    </div>
  );

  const isOrganiser = activity.organiserId === String(user?.id);
  const spotsLeft = Math.max(activity.maxParticipants - activity.currentParticipants, 0);

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-5xl mx-auto p-4 md:p-6 space-y-6">
        <button onClick={() => navigate(-1)} className="flex items-center gap-2 text-sm text-gray-600 hover:text-gray-900 transition-colors">
          <ArrowLeft className="h-4 w-4" /> Back
        </button>

        {/* Hero */}
        <motion.div initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }}
          className="relative h-72 md:h-96 rounded-2xl overflow-hidden shadow-lg">
          <img src={activity.imageUrl} alt={activity.title} className="w-full h-full object-cover"
            onError={e => { (e.target as HTMLImageElement).src = getActivityFallback(activity); }} />
          <div className="absolute inset-0 bg-gradient-to-t from-black/70 via-black/20 to-transparent" />
          <div className="absolute bottom-5 left-5 right-5 text-white">
            <span className="bg-white/20 backdrop-blur-sm text-white text-xs px-3 py-1 rounded-full mb-2 inline-block">
              {activity.category}
            </span>
            <h1 className="text-2xl md:text-3xl font-bold mb-1">{activity.title}</h1>
            <div className="flex items-center gap-2">
              <img src={activity.organiserAvatar} alt={activity.organiserName}
                className="w-8 h-8 rounded-full border-2 border-white object-cover"
                onError={e => { (e.target as HTMLImageElement).src = `https://ui-avatars.com/api/?name=${activity.organiserName}&size=60&background=5661f6&color=fff`; }} />
              <span className="text-sm font-medium">By {activity.organiserName}</span>
            </div>
          </div>
        </motion.div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Main info */}
          <div className="lg:col-span-2 space-y-5">
            <div className="bg-white rounded-2xl p-6 space-y-4">
              <div>
                <h2 className="text-lg font-semibold mb-2">About this activity</h2>
                <p className="text-gray-700 leading-relaxed">{activity.description}</p>
              </div>
              <hr />
              <div className="space-y-3">
                {[
                  { icon: Calendar, label: 'Date', value: fmtDate(activity.date) },
                  { icon: Clock, label: 'Time', value: activity.startTime ? `${fmtTime(activity.startTime)} – ${fmtTime(activity.endTime)}` : 'Visit official website for more details' },
                  { icon: MapPin, label: 'Location', value: activity.location },
                  { icon: Users, label: 'Participants', value: `${activity.currentParticipants} / ${activity.maxParticipants} going${spotsLeft > 0 ? ` · ${spotsLeft} spot${spotsLeft !== 1 ? 's' : ''} left` : ' · Full'}` },
                ].map(({ icon: Icon, label, value }) => (
                  <div key={label} className="flex items-start gap-3">
                    <Icon className="h-5 w-5 text-[#5661f6] mt-0.5 flex-shrink-0" />
                    <div><p className="text-xs font-medium text-gray-400 uppercase tracking-wide">{label}</p><p className="text-gray-800 text-sm mt-0.5">{value}</p></div>
                  </div>
                ))}
                {activity.externalLink && (
                  <a href={activity.externalLink} target="_blank" rel="noopener noreferrer"
                    className="flex items-center gap-2 text-sm text-[#5661f6] hover:underline">
                    <ExternalLink className="h-4 w-4" /> Official registration / booking →
                    <span className="text-xs text-gray-400">(opens external site)</span>
                  </a>
                )}
              </div>
            </div>

            {/* Interested neighbours */}
            <AnimatePresence>
              {isInterested && (
                <motion.div initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }}
                  exit={{ opacity: 0, height: 0 }} className="bg-white rounded-2xl p-6">
                  <h3 className="font-semibold mb-1">Interested Neighbours</h3>
                  <p className="text-sm text-gray-500 mb-4">Others interested in this activity from nearby areas:</p>
                  {neighbours.length === 0 ? (
                    <p className="text-sm text-gray-400">You're the first! Check back later.</p>
                  ) : (
                    <div className="space-y-3">
                      {neighbours.map((n: any, i: number) => (
                        <div key={i} className="flex items-center justify-between p-3 bg-gray-50 rounded-xl">
                          <div className="flex items-center gap-3">
                            <div className="w-10 h-10 rounded-full bg-[#5661f6]/20 flex items-center justify-center text-[#5661f6] font-semibold">
                              {n.planningArea?.[0] || '?'}
                            </div>
                            <div>
                              <p className="text-sm font-medium">Neighbour from {n.planningArea}</p>
                              {n.commonInterests > 0 && (
                                <p className="text-xs text-gray-400">{n.commonInterests} common interest{n.commonInterests !== 1 ? 's' : ''}</p>
                              )}
                            </div>
                          </div>
                          {n.requestStatus === 'ACCEPTED' || n.requestStatus === 'received_ACCEPTED' ? (
                            <button
                              onClick={() => n.connectionId && navigate(`/messages/${n.connectionId}`)}
                              className="flex items-center gap-1.5 px-3 py-1.5 bg-green-100 text-green-700 text-xs rounded-lg font-medium hover:bg-green-200 transition-colors"
                            >
                              <MessageSquare className="h-3.5 w-3.5" /> Chat now
                            </button>
                          ) : n.requestStatus === 'PENDING' ? (
                            <button onClick={() => handleCancelRequest(String(n.requestId), String(n.participantId))}
                              className="flex items-center gap-1.5 px-3 py-1.5 bg-gray-100 text-gray-500 text-xs rounded-lg hover:bg-red-50 hover:text-red-500 transition-colors">
                              Request Sent · Withdraw
                            </button>
                          ) : n.requestStatus === 'received_PENDING' ? (
                            <button onClick={() => handleAcceptRequest(String(n.requestId), String(n.participantId))}
                              className="flex items-center gap-1.5 px-3 py-1.5 bg-orange-500 text-white text-xs rounded-lg hover:bg-orange-600 transition-colors">
                              <MessageSquare className="h-3.5 w-3.5" /> Accept
                            </button>
                          ) : (
                            <button disabled={sendingRequest}
                              onClick={() => handleSendRequest(n.participantId)}
                              className="flex items-center gap-1.5 px-3 py-1.5 bg-[#5661f6] text-white text-xs rounded-lg hover:bg-[#4551e6] transition-colors disabled:opacity-60">
                              <MessageSquare className="h-3.5 w-3.5" /> Connect
                            </button>
                          )}
                        </div>
                      ))}
                    </div>
                  )}
                </motion.div>
              )}
            </AnimatePresence>
          </div>

          {/* Action sidebar */}
          <div className="space-y-4">
            {/* Weather card */}
            {weather && (
              <div className="bg-white rounded-2xl overflow-hidden">
                <div className="bg-sky-500 px-4 py-3 text-white flex items-center gap-2">
                  <CloudSun className="h-4 w-4" />
                  <div>
                    <p className="font-semibold text-sm">24-Hour Forecast</p>
                    {weather.general?.validPeriod?.text && (
                      <p className="text-xs text-sky-100 mt-0.5">{weather.general.validPeriod.text}</p>
                    )}
                  </div>
                </div>
                <div className="p-4 space-y-3">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      <span className="text-2xl">{WEATHER_ICONS[weather.general?.forecast?.text] || '🌤️'}</span>
                      <span className="text-sm font-medium text-gray-800">{weather.general?.forecast?.text}</span>
                    </div>
                    <span className="text-sm font-semibold text-sky-600">
                      {weather.general?.temperature?.low}°–{weather.general?.temperature?.high}°C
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
                  <p className="text-xs text-gray-400 text-right">Source: data.gov.sg / NEA</p>
                </div>
              </div>
            )}

            <div className="bg-white rounded-2xl p-5 space-y-3">
              {isOrganiser ? (
                <>
                  <h3 className="font-semibold">Organiser Options</h3>
                  <button onClick={() => navigate(`/activities/${activityId}/edit`)}
                    className="w-full flex items-center justify-center gap-2 py-2.5 border border-gray-200 rounded-xl text-sm hover:bg-gray-50 transition-colors">
                    <Edit className="h-4 w-4" /> Edit Activity
                  </button>
                  <button onClick={() => navigate('/analytics/' + activityId)}
                    className="w-full flex items-center justify-center gap-2 py-2.5 border border-gray-200 rounded-xl text-sm hover:bg-gray-50 transition-colors">
                    View Analytics
                  </button>
                  <button onClick={() => setShowDeleteDialog(true)}
                    className="w-full flex items-center justify-center gap-2 py-2.5 bg-red-50 border border-red-200 text-red-600 rounded-xl text-sm hover:bg-red-100 transition-colors">
                    <Trash className="h-4 w-4" /> Delete Activity
                  </button>

                  {/* Participants list */}
                  <hr />
                  <h3 className="font-semibold text-sm">
                    Participants ({participants.length})
                  </h3>
                  {participants.length === 0 ? (
                    <p className="text-xs text-gray-400">No one has registered interest yet.</p>
                  ) : (
                    <div className="space-y-2">
                      {participants.map((p: any) => (
                        <div key={p.participantId} className="flex items-center justify-between gap-2 p-2 bg-gray-50 rounded-xl">
                          <div className="flex items-center gap-2 min-w-0">
                            <div className="w-8 h-8 rounded-full bg-[#5661f6]/20 flex items-center justify-center text-[#5661f6] text-xs font-semibold flex-shrink-0">
                              {p.name?.[0] || '?'}
                            </div>
                            <div className="min-w-0">
                              <p className="text-xs font-medium truncate">{p.name}</p>
                              <p className="text-xs text-gray-400 truncate">{p.planningArea}</p>
                            </div>
                          </div>
                          <button
                            onClick={() => handleMessageParticipant(String(p.participantId))}
                            disabled={messagingParticipant === String(p.participantId)}
                            className="flex items-center gap-1 px-2.5 py-1.5 bg-[#5661f6] text-white text-xs rounded-lg hover:bg-[#4551e6] transition-colors disabled:opacity-60 flex-shrink-0">
                            <MessageSquare className="h-3 w-3" /> Message
                          </button>
                        </div>
                      ))}
                    </div>
                  )}
                </>
              ) : (
                <>
                  <h3 className="font-semibold">Join this activity</h3>
                  {isInterested ? (
                    <>
                      <button disabled className="w-full py-2.5 bg-green-500 text-white rounded-xl text-sm font-medium">✓ Interested</button>
                      <button onClick={handleToggleInterest}
                        className="w-full py-2.5 border border-red-300 text-red-500 rounded-xl text-sm hover:bg-red-50 transition-colors">
                        Withdraw interest
                      </button>
                      <button onClick={() => navigate('/messages')}
                        className="w-full flex items-center justify-center gap-2 py-2.5 bg-[#5661f6] text-white rounded-xl text-sm font-medium hover:bg-[#4551e6] transition-colors">
                        <MessageSquare className="h-4 w-4" /> Go to Messages
                      </button>
                    </>
                  ) : (
                    <button onClick={handleToggleInterest} disabled={spotsLeft === 0}
                      className="w-full py-2.5 bg-[#5661f6] text-white rounded-xl text-sm font-medium hover:bg-[#4551e6] transition-colors disabled:opacity-50 disabled:cursor-not-allowed">
                      {spotsLeft === 0 ? 'Activity Full' : "I'm Interested"}
                    </button>
                  )}
                  {spotsLeft > 0 && spotsLeft <= 5 && (
                    <p className="text-xs text-orange-600 bg-orange-50 rounded-lg px-3 py-2 text-center">
                      🔥 Only {spotsLeft} spot{spotsLeft !== 1 ? 's' : ''} left!
                    </p>
                  )}
                </>
              )}
            </div>
          </div>
        </div>
      </div>

      <AlertDialog open={showDeleteDialog} onOpenChange={setShowDeleteDialog}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete this activity?</AlertDialogTitle>
            <AlertDialogDescription>
              "{activity.title}" will be permanently removed. Interested participants will be notified.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <AlertDialogAction onClick={handleDelete} className="bg-red-600 hover:bg-red-700 text-white">Delete</AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
