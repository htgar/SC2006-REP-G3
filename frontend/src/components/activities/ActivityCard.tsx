import React from 'react';
import { Calendar, Clock, MapPin, Users } from 'lucide-react';
import { Activity, getActivityFallback } from '../../types';
import { motion } from 'motion/react';

interface Props {
  activity: Activity;
  onSelect?: () => void;
  isSelected?: boolean;
  showInterestButton?: boolean;
  isInterested?: boolean;
  onToggleInterest?: (e: React.MouseEvent) => void;
  isOrganiser?: boolean;
}

export const ActivityCard: React.FC<Props> = ({
  activity, onSelect, isSelected = false,
  showInterestButton = true, isInterested = false, onToggleInterest, isOrganiser = false,
}) => {
  const formatDate = (d: string) =>
    new Date(d).toLocaleDateString('en-SG', { weekday: 'short', month: 'short', day: 'numeric', timeZone: 'Asia/Singapore' });

  const fmtTime = (t: string) => {
    if (!t) return '';
    const [h, m] = t.split(':');
    const hr = parseInt(h);
    return `${hr === 0 ? 12 : hr > 12 ? hr - 12 : hr}:${m} ${hr >= 12 ? 'PM' : 'AM'}`;
  };

  const spotsLeft = Math.max(activity.maxParticipants - activity.currentParticipants, 0);

  const getCategoryColor = (cat: string) => ({
    Sports: 'bg-orange-100 text-orange-800', Food: 'bg-red-100 text-red-800',
    Social: 'bg-blue-100 text-blue-800', Community: 'bg-green-100 text-green-800',
    Arts: 'bg-purple-100 text-purple-800', Culture: 'bg-pink-100 text-pink-800',
    Wellness: 'bg-teal-100 text-teal-800', Education: 'bg-yellow-100 text-yellow-800',
  }[cat] || 'bg-gray-100 text-gray-800');

  return (
    <motion.div whileHover={{ y: -3 }} transition={{ duration: 0.15 }}>
      <div
        onClick={onSelect}
        className={`bg-white rounded-2xl overflow-hidden cursor-pointer transition-all ${
          isSelected ? 'ring-2 ring-[#5661f6] shadow-lg' : 'shadow-sm hover:shadow-md'
        }`}
      >
        <div className="relative h-44 overflow-hidden bg-gray-100">
          <img src={activity.imageUrl} alt={activity.title}
            className="w-full h-full object-cover"
            onError={e => { (e.target as HTMLImageElement).src = getActivityFallback(activity); }}
          />
          <span className={`absolute top-3 left-3 px-2.5 py-1 rounded-full text-xs font-medium ${getCategoryColor(activity.category)}`}>
            {activity.category}
          </span>
          {spotsLeft > 0 && spotsLeft <= 5 && (
            <span className="absolute top-3 right-3 px-2.5 py-1 rounded-full text-xs font-semibold bg-red-500 text-white">
              {spotsLeft} left
            </span>
          )}
        </div>

        <div className="p-4 space-y-2.5">
          <h3 className="font-semibold text-[15px] line-clamp-2 leading-snug">{activity.title}</h3>

          <div className="space-y-1.5 text-[13px] text-gray-600">
            <div className="flex items-center gap-1.5">
              <Calendar className="h-3.5 w-3.5 flex-shrink-0" />
              <span>{formatDate(activity.date)}</span>
              <span className="text-gray-300">•</span>
              <Clock className="h-3.5 w-3.5 flex-shrink-0" />
              <span>{fmtTime(activity.startTime)} – {fmtTime(activity.endTime)}</span>
            </div>
            <div className="flex items-center gap-1.5">
              <MapPin className="h-3.5 w-3.5 flex-shrink-0" />
              <span className="truncate">{activity.neighbourhood}</span>
            </div>
            <div className="flex items-center gap-1.5">
              <Users className="h-3.5 w-3.5 flex-shrink-0" />
              <span>{activity.currentParticipants}/{activity.maxParticipants} going</span>
            </div>
          </div>

          <div className="flex items-center gap-2 pt-1 border-t border-gray-50">
            <img src={activity.organiserAvatar} alt={activity.organiserName}
              className="w-6 h-6 rounded-full object-cover flex-shrink-0"
              onError={e => { (e.target as HTMLImageElement).src = `https://ui-avatars.com/api/?name=${activity.organiserName}&size=60&background=5661f6&color=fff`; }}
            />
            <p className="text-xs text-gray-500 truncate">by {activity.organiserName}</p>
          </div>

          {showInterestButton && onToggleInterest && (
            isOrganiser ? (
              <button disabled
                className="w-full py-2 rounded-xl text-sm font-medium bg-[#5661f6]/10 text-[#5661f6]">
                Hosting
              </button>
            ) : (
              <button
                onClick={e => { e.stopPropagation(); onToggleInterest(e); }}
                className={`w-full py-2 rounded-xl text-sm font-medium transition-all ${
                  isInterested
                    ? 'bg-[#5661f6] text-white'
                    : 'border border-[#5661f6] text-[#5661f6] hover:bg-[#5661f6]/5'
                }`}
              >
                {isInterested ? 'Interested ✓' : "I'm Interested"}
              </button>
            )
          )}
        </div>
      </div>
    </motion.div>
  );
};

export default ActivityCard;
