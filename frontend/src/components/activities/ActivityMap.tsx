/**
 * ActivityMap — Leaflet map with colour-coded category pins
 * Groups with 2+ events at the same coordinate show a cluster pin.
 * Clicking a cluster pin shows a confirmation popup before viewing.
 */
import React, { useEffect, useRef } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { Activity } from '../../types';
import apiClient from '../../services/api';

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

const JITTER_RADIUS_DEG = 0.00025;
const CLUSTER_THRESHOLD = 5; // groups larger than this get a cluster pin instead of jitter

interface Props {
  activities: Activity[];
  selectedActivity: Activity | null;
  onSelectActivity: (a: Activity) => void;
  onViewDetails?: (a: Activity) => void;
  onClusterClick?: (activities: Activity[]) => void;
  onOnlineClick?: (activities: Activity[]) => void;
  onMapClick?: (lat: number, lng: number) => void;
  pickMode?: boolean;
  pickedLatLng?: { lat: number; lng: number } | null;
  showCycling?: boolean;
  showSportsSG?: boolean;
  userLocation?: { lat: number; lng: number } | null;
}

export const ActivityMap: React.FC<Props> = ({
  activities, selectedActivity, onSelectActivity, onViewDetails, onClusterClick, onOnlineClick,
  onMapClick, pickMode = false, pickedLatLng, showCycling = false, showSportsSG = false,
  userLocation,
}) => {
  const mapRef = useRef<HTMLDivElement>(null);
  const mapInstance = useRef<L.Map | null>(null);
  const userLocationMarker = useRef<L.Marker | null>(null);
  const markers = useRef<L.Marker[]>([]);
  const pickMarker = useRef<L.Marker | null>(null);
  const cyclingLayer = useRef<L.GeoJSON | null>(null);
  const sportsSGLayer = useRef<L.LayerGroup | null>(null);
  const weatherSticker = useRef<L.Control | null>(null);
  const weatherCache = useRef<{ weather: any; uv: any; psi: any } | null>(null);
  const onlineControl = useRef<L.Control | null>(null);

  // Initialise map
  useEffect(() => {
    if (!mapRef.current || mapInstance.current) return;
    const map = L.map(mapRef.current).setView([1.3521, 103.8198], 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 19,
    }).addTo(map);
    if (pickMode && onMapClick) {
      map.on('click', (e: L.LeafletMouseEvent) => onMapClick(e.latlng.lat, e.latlng.lng));
    }
    mapInstance.current = map;
    return () => { mapInstance.current?.remove(); mapInstance.current = null; };
  }, []);

  // Cycling routes overlay
  useEffect(() => {
    if (!mapInstance.current) return;
    if (!showCycling) {
      if (cyclingLayer.current) { cyclingLayer.current.remove(); cyclingLayer.current = null; }
      return;
    }
    apiClient.get('/map-layers/cycling')
      .then(res => {
        if (!mapInstance.current) return;
        if (cyclingLayer.current) cyclingLayer.current.remove();
        cyclingLayer.current = L.geoJSON(res.data, {
          style: { color: '#16a34a', weight: 2.5, opacity: 0.75, dashArray: '6, 4' },
        }).addTo(mapInstance.current);
      })
      .catch(err => console.error('[Map] Failed to load cycling routes:', err));
  }, [showCycling]);

  // SportsSG facilities overlay
  useEffect(() => {
    if (!mapInstance.current) return;
    if (!showSportsSG) {
      if (sportsSGLayer.current) { sportsSGLayer.current.remove(); sportsSGLayer.current = null; }
      return;
    }
    apiClient.get('/map-layers/sportssg')
      .then(res => {
        if (!mapInstance.current) return;
        if (sportsSGLayer.current) sportsSGLayer.current.remove();
        const group = L.layerGroup();
        const iconSize = 28;
        const customIcon = L.icon({
          iconUrl: '/activesg-logo.png',
          iconSize: [iconSize, iconSize],
          iconAnchor: [iconSize / 2, iconSize],
          popupAnchor: [0, -iconSize],
        });
        (res.data.features || []).forEach((feature: any) => {
          const coords = feature.geometry?.coordinates;
          const props = feature.properties || {};
          if (!coords || coords.length < 2) return;
          const name = props.VENUE || 'SportsSG Facility';
          const block = props.ADDRESSBLOCKHOUSENUMBER || '';
          const street = props.ADDRESSSTREETNAME || '';
          const postal = props.POSTAL_CODE || '';
          const address = [block, street].filter(Boolean).join(' ') + (postal ? `, Singapore ${postal}` : '');
          const detailsUrl = props.DETAILS || '';
          L.marker([coords[1], coords[0]], { icon: customIcon })
            .bindPopup(
              `<div style="min-width:200px">
                <div style="display:flex;align-items:center;gap:6px;margin-bottom:6px">
                  <img src="/activesg-logo.png" style="width:20px;height:20px;object-fit:contain" alt=""/>
                  <p style="font-weight:700;font-size:13px;margin:0;line-height:1.3">${name}</p>
                </div>
                <p style="font-size:11px;color:#374151;margin:0 0 6px">📍 ${address}</p>
                ${detailsUrl ? `<a href="${detailsUrl}" target="_blank" rel="noopener noreferrer"
                  style="font-size:11px;color:#5661f6;text-decoration:none">View on ActiveSG ↗</a>` : ''}
              </div>`,
              { maxWidth: 240 }
            )
            .addTo(group);
        });
        group.addTo(mapInstance.current);
        sportsSGLayer.current = group;
      })
      .catch(err => console.error('[Map] Failed to load SportsSG facilities:', err));
  }, [showSportsSG]);

  // User location beacon
  useEffect(() => {
    if (!mapInstance.current) return;
    if (!userLocation) {
      if (userLocationMarker.current) { userLocationMarker.current.remove(); userLocationMarker.current = null; }
      return;
    }
    if (!document.getElementById('gj-user-location-style')) {
      const style = document.createElement('style');
      style.id = 'gj-user-location-style';
      style.textContent = `
        @keyframes gj-pulse { 0%,100%{transform:scale(1);opacity:0.4} 50%{transform:scale(1.8);opacity:0} }
        .gj-user-beacon-pulse { animation: gj-pulse 2s ease-out infinite; }
      `;
      document.head.appendChild(style);
    }
    const icon = L.divIcon({
      html: `
        <div style="position:relative;width:22px;height:22px;display:flex;align-items:center;justify-content:center">
          <div class="gj-user-beacon-pulse" style="position:absolute;width:22px;height:22px;border-radius:50%;background:#4285f4;"></div>
          <div style="width:14px;height:14px;border-radius:50%;background:#4285f4;border:2.5px solid white;
            box-shadow:0 2px 8px rgba(66,133,244,0.6);position:relative;z-index:1;"></div>
        </div>`,
      className: '',
      iconSize: [22, 22],
      iconAnchor: [11, 11],
    });
    if (userLocationMarker.current) {
      userLocationMarker.current.setLatLng([userLocation.lat, userLocation.lng]);
      userLocationMarker.current.setIcon(icon);
    } else {
      userLocationMarker.current = L.marker([userLocation.lat, userLocation.lng], { icon, zIndexOffset: 1000 })
        .addTo(mapInstance.current);
    }
  }, [userLocation]);

  // Pick-mode marker
  useEffect(() => {
    if (!mapInstance.current || !pickMode) return;
    if (pickedLatLng) {
      if (pickMarker.current) pickMarker.current.remove();
      pickMarker.current = L.marker([pickedLatLng.lat, pickedLatLng.lng]).addTo(mapInstance.current);
      mapInstance.current.setView([pickedLatLng.lat, pickedLatLng.lng], 15);
    }
  }, [pickedLatLng, pickMode]);

  // Activity markers
  useEffect(() => {
    if (!mapInstance.current || pickMode) return;
    markers.current.forEach(m => m.remove());
    markers.current = [];

    // Split out online events — they don't get map pins
    const mapActivities = activities.filter(a => a.location !== 'Online');

    // Group activities by exact coordinate
    const coordKey = (lat: number, lng: number) => `${lat.toFixed(6)},${lng.toFixed(6)}`;
    const groups = new Map<string, number[]>();
    mapActivities.forEach((activity, idx) => {
      const key = coordKey(activity.coordinates.lat, activity.coordinates.lng);
      if (!groups.has(key)) groups.set(key, []);
      groups.get(key)!.push(idx);
    });

    // Compute render positions: jitter small groups, cluster large ones
    const renderPos = new Map<string, { lat: number; lng: number }>();
    const clusterKeys = new Set<string>(); // coord keys that will be rendered as clusters

    groups.forEach((indices, key) => {
      const { lat: baseLat, lng: baseLng } = mapActivities[indices[0]].coordinates;
      const N = indices.length;
      if (N > CLUSTER_THRESHOLD) {
        clusterKeys.add(key);
      } else {
        indices.forEach((actIdx, i) => {
          const id = mapActivities[actIdx].id;
          if (N === 1) {
            renderPos.set(id, { lat: baseLat, lng: baseLng });
          } else {
            const angle = Math.PI / 2 + (2 * Math.PI / N) * i;
            renderPos.set(id, {
              lat: baseLat + JITTER_RADIUS_DEG * Math.sin(angle),
              lng: baseLng + JITTER_RADIUS_DEG * Math.cos(angle),
            });
          }
        });
      }
    });

    const p2 = (t: string) => {
      if (!t) return '';
      const [h, m] = t.split(':'); const hr = parseInt(h);
      return `${hr > 12 ? hr - 12 : hr || 12}:${m} ${hr >= 12 ? 'PM' : 'AM'}`;
    };

    // Render individual / jittered markers
    mapActivities.forEach(activity => {
      const key = coordKey(activity.coordinates.lat, activity.coordinates.lng);
      if (clusterKeys.has(key)) return; // skip — rendered as cluster below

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

      const popup = `
        <div style="border-radius:12px;overflow:hidden;width:260px">
          <img src="${activity.imageUrl}" alt="" style="width:100%;height:110px;object-fit:cover"
            onerror="this.src='https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=400'"/>
          <div style="padding:10px">
            <p style="font-weight:600;font-size:13px;margin:0 0 4px;line-height:1.3">${activity.title}</p>
            <p style="font-size:11px;color:#6b7280;margin:0 0 6px">📍 ${activity.location}</p>
            <p style="font-size:11px;color:#374151;margin:0 0 8px">
              📅 ${new Date(activity.date).toLocaleDateString('en-SG', { day: 'numeric', month: 'short', timeZone: 'Asia/Singapore' })}
              &nbsp;•&nbsp;${activity.startTime ? `${p2(activity.startTime)} – ${p2(activity.endTime)}` : 'See website'}<br/>
              👥 ${activity.currentParticipants}/${activity.maxParticipants} going
            </p>
            <button onclick="window.__gjViewDetail('${activity.id}')"
              style="width:100%;background:#5661f6;color:white;border:none;padding:7px;
                border-radius:8px;font-size:12px;font-weight:500;cursor:pointer">
              View Details
            </button>
          </div>
        </div>`;

      const pos = renderPos.get(activity.id)!;
      const marker = L.marker([pos.lat, pos.lng], { icon })
        .addTo(mapInstance.current!)
        .on('click', () => onSelectActivity(activity))
        .on('mouseover', function(this: L.Marker) { this.openPopup(); })
        .on('mouseout', function(this: L.Marker) { this.closePopup(); })
        .bindPopup(popup, { maxWidth: 280, closeButton: false, autoPan: false });

      if (isSelected) {
        marker.openPopup();
        mapInstance.current!.setView([pos.lat, pos.lng], 15, { animate: true });
      }
      markers.current.push(marker);
    });

    // Render cluster pins (one per unique coordinate with >CLUSTER_THRESHOLD events)
    const renderedClusters = new Set<string>();
    mapActivities.forEach(activity => {
      const key = coordKey(activity.coordinates.lat, activity.coordinates.lng);
      if (!clusterKeys.has(key) || renderedClusters.has(key)) return;
      renderedClusters.add(key);

      const clusterActivities = (groups.get(key) || []).map(i => mapActivities[i]);
      const N = clusterActivities.length;
      const { lat, lng } = activity.coordinates;

      const clusterIcon = L.divIcon({
        html: `
          <div style="position:relative;width:52px;height:52px;display:flex;align-items:center;justify-content:center">
            <div style="position:absolute;inset:0;border-radius:50%;background:#5661f6;opacity:0.15;"></div>
            <div style="background:#5661f6;color:white;border-radius:50%;width:40px;height:40px;
              display:flex;align-items:center;justify-content:center;font-weight:700;font-size:14px;
              border:2.5px solid white;box-shadow:0 2px 10px rgba(86,97,246,0.5)">
              ${N}
            </div>
          </div>`,
        className: '',
        iconSize: [52, 52],
        iconAnchor: [26, 26],
        popupAnchor: [0, -30],
      });

      const clusterPopup = `
        <div style="width:240px;padding:4px 2px;font-family:system-ui,sans-serif">
          <p style="font-weight:700;font-size:14px;margin:0 0 6px;color:#111">
            ${N} events at this location
          </p>
          <p style="font-size:12px;color:#6b7280;margin:0 0 14px;line-height:1.5">
            There are too many events here to display individually. Would you like to view them all in a list?
          </p>
          <div style="display:flex;gap:8px">
            <button onclick="window.__gjClusterView('${key}')"
              style="flex:1;background:#5661f6;color:white;border:none;padding:8px;
                border-radius:8px;font-size:12px;font-weight:600;cursor:pointer">
              View Events
            </button>
            <button onclick="window.__gjClusterClose()"
              style="flex:1;background:#f3f4f6;color:#374151;border:none;padding:8px;
                border-radius:8px;font-size:12px;font-weight:600;cursor:pointer">
              Close
            </button>
          </div>
        </div>`;

      const marker = L.marker([lat, lng], { icon: clusterIcon })
        .addTo(mapInstance.current!)
        .bindPopup(clusterPopup, { maxWidth: 260, closeButton: false, autoPan: true })
        .on('click', function(this: L.Marker) { this.openPopup(); });

      markers.current.push(marker);
    });

    (window as any).__gjViewDetail = (id: string) => {
      const a = activities.find(x => x.id === id);
      if (a) { onViewDetails ? onViewDetails(a) : onSelectActivity(a); }
    };

    (window as any).__gjClusterView = (key: string) => {
      const indices = groups.get(key) || [];
      const clusterActivities = indices.map(i => activities[i]);
      if (onClusterClick) onClusterClick(clusterActivities);
      // Close any open popup
      mapInstance.current?.closePopup();
    };

    (window as any).__gjClusterClose = () => {
      mapInstance.current?.closePopup();
    };
  }, [activities, selectedActivity]);

  // Online events widget
  useEffect(() => {
    if (!mapInstance.current || pickMode || !onOnlineClick) return;

    const onlineActivities = activities.filter(a => a.location === 'Online');
    const bySource = new Map<string, Activity[]>();
    for (const a of onlineActivities) {
      const src = a.sourceName || 'Other';
      if (!bySource.has(src)) bySource.set(src, []);
      bySource.get(src)!.push(a);
    }

    if (onlineControl.current) { onlineControl.current.remove(); onlineControl.current = null; }
    if (bySource.size === 0) return;

    const control = (L as any).control({ position: 'bottomright' });
    control.onAdd = () => {
      const div = L.DomUtil.create('div', 'leaflet-control');
      const buttons = Array.from(bySource.entries()).map(([src, acts]) =>
        `<button onclick="window.__gjOnlineSource('${src.replace(/'/g, "\\'")}')"
          style="width:100%;text-align:left;background:#f0f1ff;color:#3730a3;border:none;
            padding:6px 8px;border-radius:8px;font-size:11px;font-weight:600;cursor:pointer;
            display:flex;justify-content:space-between;align-items:center;margin:0">
          <span>${src}</span>
          <span style="background:#5661f6;color:white;border-radius:999px;padding:1px 7px;font-size:10px;margin-left:6px">${acts.length}</span>
        </button>`
      ).join('');
      div.innerHTML = `
        <div style="width:220px;background:white;border:1px solid #e5e7eb;border-radius:14px;
          padding:10px 12px;box-shadow:0 4px 16px rgba(0,0,0,0.12)">
          <p style="margin:0 0 8px;font-size:11px;color:#6b7280;font-weight:700;letter-spacing:0.04em">🖥️ ONLINE EVENTS</p>
          <div style="display:flex;flex-direction:column;gap:4px">${buttons}</div>
        </div>`;
      L.DomEvent.disableClickPropagation(div);
      return div;
    };
    control.addTo(mapInstance.current!);
    onlineControl.current = control;

    (window as any).__gjOnlineSource = (src: string) => {
      const acts = bySource.get(src) || [];
      onOnlineClick(acts);
    };

    return () => { if (onlineControl.current) { onlineControl.current.remove(); onlineControl.current = null; } };
  }, [activities, pickMode]);

  useEffect(() => {
    if (!mapInstance.current || pickMode) return;

    const ensureWeatherSticker = async () => {
      try {
        if (!weatherCache.current) {
          const [weatherRes, uvRes, psiRes] = await Promise.all([
            apiClient.get('/map-layers/weather'),
            apiClient.get('/map-layers/uv'),
            apiClient.get('/map-layers/psi'),
          ]);
          weatherCache.current = { weather: weatherRes.data, uv: uvRes.data, psi: psiRes.data };
        }
        if (weatherSticker.current) { weatherSticker.current.remove(); weatherSticker.current = null; }
        const sticker = (L as any).control({ position: 'bottomleft' });
        sticker.onAdd = () => {
          const div = L.DomUtil.create('div', 'leaflet-control');
          const forecast = weatherCache.current?.weather?.general?.forecast?.text || 'Partly Cloudy';
          const tempLow = weatherCache.current?.weather?.general?.temperature?.low;
          const tempHigh = weatherCache.current?.weather?.general?.temperature?.high;
          const uvValue = weatherCache.current?.uv?.value;
          const centralPsi = weatherCache.current?.psi?.regions?.central;
          div.innerHTML = `
            <div style="width:220px;background:linear-gradient(135deg,#dbeafe,#eef2ff);border:1px solid #bfdbfe;border-radius:14px;padding:10px 12px;box-shadow:0 8px 22px rgba(30,58,138,0.16)">
              <div style="display:flex;align-items:center;justify-content:space-between;gap:8px">
                <div>
                  <p style="margin:0;font-size:11px;color:#1d4ed8;font-weight:700;letter-spacing:0.04em">WEATHER BUDDY</p>
                  <p style="margin:2px 0 0;font-size:12px;color:#1f2937;font-weight:600">${forecast}</p>
                </div>
                <span style="font-size:24px">${forecast.includes('Rain') ? '🌧️' : forecast.includes('Cloud') ? '⛅' : '🌤️'}</span>
              </div>
              <div style="margin-top:8px;display:flex;gap:6px;flex-wrap:wrap">
                <span style="font-size:11px;background:#ffffffb3;color:#1f2937;border-radius:999px;padding:3px 8px">🌡️ ${tempLow ?? '-'}-${tempHigh ?? '-'}°C</span>
                <span style="font-size:11px;background:#ffffffb3;color:#1f2937;border-radius:999px;padding:3px 8px">☀️ UV ${uvValue ?? '-'}</span>
                <span style="font-size:11px;background:#ffffffb3;color:#1f2937;border-radius:999px;padding:3px 8px">🌫️ PSI ${centralPsi ?? '-'}</span>
              </div>
            </div>
          `;
          return div;
        };
        sticker.addTo(mapInstance.current!);
        weatherSticker.current = sticker;
      } catch {}
    };

    ensureWeatherSticker();
    return () => { if (weatherSticker.current) { weatherSticker.current.remove(); weatherSticker.current = null; } };
  }, [pickMode]);

  return (
    <div ref={mapRef} className="w-full h-full"
      style={{ minHeight: 400, cursor: pickMode ? 'crosshair' : 'grab' }} />
  );
};

export default ActivityMap;
