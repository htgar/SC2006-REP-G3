/**
 * GoJio Platform - Activity List Component
 * FR 2.3: List view toggle
 */

import React from 'react';
import ActivityCard from './ActivityCard';

interface ActivityListProps {
  activities: Array<{
    activityId: number;
    title: string;
    category: string;
    address: string;
    startTime: string | Date;
    imageUrl?: string;
    interestedCount?: number;
  }>;
  layout?: 'grid' | 'list';
}

const ActivityList: React.FC<ActivityListProps> = ({
  activities,
  layout = 'grid',
}) => {
  if (activities.length === 0) {
    return (
      <div className="h-full flex items-center justify-center text-gray-500">
        <div className="text-center">
          <p className="text-4xl mb-2">🔍</p>
          <p>No activities found</p>
          <p className="text-sm">Try adjusting your filters</p>
        </div>
      </div>
    );
  }

  return (
    <div className="p-6 overflow-auto h-full">
      <div
        className={
          layout === 'grid'
            ? 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6'
            : 'space-y-4'
        }
      >
        {activities.map((activity) => (
          <ActivityCard
            key={activity.activityId}
            activity={activity}
            variant={layout === 'list' ? 'compact' : 'default'}
          />
        ))}
      </div>
    </div>
  );
};

export default ActivityList;
