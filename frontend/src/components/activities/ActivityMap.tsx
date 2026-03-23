/**
 * ActivityMap — Leaflet map with colour-coded category pins
 * FR 2.1.x: Singapore map, colour-coded pins, zoom clustering
 */
import React, { useEffect, useRef } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { Activity } from '../../types';

delete (L.Icon.Default.prototype as any)._getIconUrl;
L.Icon.Default.mergeOptions({
  iconRetinaUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-icon-2x.png',
  iconUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-icon.png',
  shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-shadow.png',
});

const CATEGORY_COLORS: Record<string, string> = {
  Sports: '#f97316', Arts: '#a855f7', Culture: '#ec4899',
  Food: '#ef4444', Social: '#3b82f6', Community: '#22c55e',
  Wellness: '#14b8a6', Education: '#eab308', Other: '#6b7280',
};

interface Props {
  activities: Activity[];
  selectedActivity: Activity | null;
  onSelectActivity: (a: Activity) => void;
  onViewDetails?: (a: Activity) => void;
  onMapClick?: (lat: number, lng: number) => void;
  pickMode?: boolean;       // shows crosshair cursor and allows coordinate picking
  pickedLatLng?: { lat: number; lng: number } | null;
}

export const ActivityMap: React.FC<Props> = ({
  activities, selectedActivity, onSelectActivity, onViewDetails,
  onMapClick, pickMode = false, pickedLatLng,
}) => {
  const mapRef = useRef<HTMLDivElement>(null);
  const mapInstance = useRef<L.Map | null>(null);
  const markers = useRef<L.Marker[]>([]);
  const pickMarker = useRef<L.Marker | null>(null);

  useEffect(() => {
    if (!mapRef.current || mapInstance.current) return;
    const map = L.map(mapRef.current).setView([1.3521, 103.8198], 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 19,
    }).addTo(map);
    if (pickMode && onMapClick) {
      map.on('click', (e: L.LeafletMouseEvent) => {
        onMapClick(e.latlng.lat, e.latlng.lng);
      });
    }
    mapInstance.current = map;
    return () => { mapInstance.current?.remove(); mapInstance.current = null; };
  }, []);

  // Show picked marker in pick mode
  useEffect(() => {
    if (!mapInstance.current || !pickMode) return;
    if (pickedLatLng) {
      if (pickMarker.current) pickMarker.current.remove();
      pickMarker.current = L.marker([pickedLatLng.lat, pickedLatLng.lng]).addTo(mapInstance.current);
      mapInstance.current.setView([pickedLatLng.lat, pickedLatLng.lng], 15);
    }
  }, [pickedLatLng, pickMode]);

  // Redraw activity markers
  useEffect(() => {
    if (!mapInstance.current || pickMode) return;
    markers.current.forEach(m => m.remove());
    markers.current = [];

    activities.forEach(activity => {
      const isSelected = selectedActivity?.id === activity.id;
      const color = CATEGORY_COLORS[activity.category] || '#6b7280';
      const sz = isSelected ? 44 : 36;

      const icon = L.divIcon({
        html: `
          <div style="position:relative;width:${sz}px;height:${sz}px">
            <svg viewBox="0 0 24 24" width="${sz}" height="${sz}" xmlns="http://www.w3.org/2000/svg"
              style="filter:drop-shadow(0 2px 6px rgba(0,0,0,0.3))">
              <path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z"
                fill="${color}" stroke="white" stroke-width="1.5"/>
            </svg>
            <div style="position:absolute;top:${sz*0.14}px;left:50%;transform:translateX(-50%);background:white;
              border-radius:50%;width:${sz*0.44}px;height:${sz*0.44}px;display:flex;align-items:center;
              justify-content:center;font-size:${sz*0.27}px;font-weight:700;color:#333">
              ${activity.currentParticipants}
            </div>
          </div>`,
        className: '',
        iconSize: [sz, sz],
        iconAnchor: [sz / 2, sz],
        popupAnchor: [0, -sz],
      });

      const p2 = (t: string) => {
        if (!t) return '';
        const [h, m] = t.split(':'); const hr = parseInt(h);
        return `${hr > 12 ? hr - 12 : hr || 12}:${m} ${hr >= 12 ? 'PM' : 'AM'}`;
      };

      const popup = `
        <div style="border-radius:12px;overflow:hidden;width:260px">
          <img src="${activity.imageUrl}" alt="" style="width:100%;height:110px;object-fit:cover"
            onerror="this.src='https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=400'"/>
          <div style="padding:10px">
            <p style="font-weight:600;font-size:13px;margin:0 0 4px;line-height:1.3">${activity.title}</p>
            <p style="font-size:11px;color:#6b7280;margin:0 0 6px">📍 ${activity.neighbourhood}</p>
            <p style="font-size:11px;color:#374151;margin:0 0 8px">
              📅 ${new Date(activity.date).toLocaleDateString('en-SG', { day: 'numeric', month: 'short' })}
              &nbsp;•&nbsp;${p2(activity.startTime)} – ${p2(activity.endTime)}<br/>
              👥 ${activity.currentParticipants}/${activity.maxParticipants} going
            </p>
            <button onclick="window.__gjViewDetail('${activity.id}')"
              style="width:100%;background:#5661f6;color:white;border:none;padding:7px;
                border-radius:8px;font-size:12px;font-weight:500;cursor:pointer">
              View Details
            </button>
          </div>
        </div>`;

      const marker = L.marker([activity.coordinates.lat, activity.coordinates.lng], { icon })
        .addTo(mapInstance.current!)
        .on('click', () => onSelectActivity(activity))
        .bindPopup(popup, { maxWidth: 280 });

      if (isSelected) {
        marker.openPopup();
        mapInstance.current!.setView([activity.coordinates.lat, activity.coordinates.lng], 15, { animate: true });
      }
      markers.current.push(marker);
    });

    (window as any).__gjViewDetail = (id: string) => {
      const a = activities.find(x => x.id === id);
      if (a) { onViewDetails ? onViewDetails(a) : onSelectActivity(a); }
    };
  }, [activities, selectedActivity]);

  return (
    <div ref={mapRef} className="w-full h-full"
      style={{ minHeight: 400, cursor: pickMode ? 'crosshair' : 'grab' }} />
  );
};

export default ActivityMap;
