const PLANNING_AREAS = [
  { name: 'Ang Mo Kio',              lat: 1.3691, lng: 103.8454 },
  { name: 'Bedok',                   lat: 1.3236, lng: 103.9273 },
  { name: 'Bishan',                  lat: 1.3526, lng: 103.8352 },
  { name: 'Boon Lay',                lat: 1.3390, lng: 103.7068 },
  { name: 'Bukit Batok',             lat: 1.3491, lng: 103.7495 },
  { name: 'Bukit Merah',             lat: 1.2819, lng: 103.8239 },
  { name: 'Bukit Panjang',           lat: 1.3774, lng: 103.7719 },
  { name: 'Bukit Timah',             lat: 1.3294, lng: 103.7959 },
  { name: 'Central Water Catchment', lat: 1.3800, lng: 103.8120 },
  { name: 'Changi',                  lat: 1.3644, lng: 103.9915 },
  { name: 'Choa Chu Kang',           lat: 1.3840, lng: 103.7470 },
  { name: 'Clementi',                lat: 1.3162, lng: 103.7649 },
  { name: 'Downtown Core',           lat: 1.2789, lng: 103.8536 },
  { name: 'Geylang',                 lat: 1.3201, lng: 103.8918 },
  { name: 'Hougang',                 lat: 1.3612, lng: 103.8863 },
  { name: 'Jurong East',             lat: 1.3329, lng: 103.7436 },
  { name: 'Jurong West',             lat: 1.3404, lng: 103.7090 },
  { name: 'Kallang',                 lat: 1.3100, lng: 103.8720 },
  { name: 'Lim Chu Kang',            lat: 1.4234, lng: 103.7185 },
  { name: 'Mandai',                  lat: 1.4013, lng: 103.8144 },
  { name: 'Marine Parade',           lat: 1.3020, lng: 103.9070 },
  { name: 'Museum',                  lat: 1.2966, lng: 103.8486 },
  { name: 'Newton',                  lat: 1.3138, lng: 103.8380 },
  { name: 'Novena',                  lat: 1.3204, lng: 103.8438 },
  { name: 'Orchard',                 lat: 1.3048, lng: 103.8318 },
  { name: 'Outram',                  lat: 1.2797, lng: 103.8395 },
  { name: 'Pasir Ris',               lat: 1.3721, lng: 103.9474 },
  { name: 'Paya Lebar',              lat: 1.3180, lng: 103.8930 },
  { name: 'Pioneer',                 lat: 1.3189, lng: 103.6960 },
  { name: 'Punggol',                 lat: 1.3984, lng: 103.9072 },
  { name: 'Queenstown',              lat: 1.2942, lng: 103.8060 },
  { name: 'River Valley',            lat: 1.2908, lng: 103.8328 },
  { name: 'Rochor',                  lat: 1.3026, lng: 103.8567 },
  { name: 'Seletar',                 lat: 1.4048, lng: 103.8694 },
  { name: 'Sembawang',               lat: 1.4491, lng: 103.8200 },
  { name: 'Sengkang',                lat: 1.3868, lng: 103.8914 },
  { name: 'Serangoon',               lat: 1.3554, lng: 103.8679 },
  { name: 'Singapore River',         lat: 1.2897, lng: 103.8466 },
  { name: 'Southern Islands',        lat: 1.2059, lng: 103.8370 },
  { name: 'Straits View',            lat: 1.2580, lng: 103.8194 },
  { name: 'Tampines',                lat: 1.3496, lng: 103.9568 },
  { name: 'Tanglin',                 lat: 1.3063, lng: 103.8132 },
  { name: 'Tengah',                  lat: 1.3741, lng: 103.7226 },
  { name: 'Toa Payoh',               lat: 1.3343, lng: 103.8563 },
  { name: 'Tuas',                    lat: 1.2966, lng: 103.6401 },
  { name: 'Western Islands',         lat: 1.2050, lng: 103.7600 },
  { name: 'Western Water Catchment', lat: 1.3828, lng: 103.7063 },
  { name: 'Woodlands',               lat: 1.4382, lng: 103.7890 },
  { name: 'Yishun',                  lat: 1.4304, lng: 103.8354 },
];

/**
 * Returns the Singapore planning area whose centroid is closest to the given coordinates.
 */
export function assignPlanningArea(lat: number, lng: number): string {
  let best = PLANNING_AREAS[0];
  let bestDist = Infinity;
  for (const pa of PLANNING_AREAS) {
    const d = (pa.lat - lat) ** 2 + (pa.lng - lng) ** 2;
    if (d < bestDist) { bestDist = d; best = pa; }
  }
  return best.name;
}
