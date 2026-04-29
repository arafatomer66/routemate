interface BBox {
  minLat: number;
  maxLat: number;
  minLng: number;
  maxLng: number;
}

function bbox(): BBox {
  return {
    minLat: Number(process.env.PILOT_BBOX_MIN_LAT ?? 23.73),
    maxLat: Number(process.env.PILOT_BBOX_MAX_LAT ?? 23.80),
    minLng: Number(process.env.PILOT_BBOX_MIN_LNG ?? 90.37),
    maxLng: Number(process.env.PILOT_BBOX_MAX_LNG ?? 90.43),
  };
}

export function inCorridor(lat: number, lng: number): boolean {
  const b = bbox();
  return lat >= b.minLat && lat <= b.maxLat && lng >= b.minLng && lng <= b.maxLng;
}

const EARTH_KM = 6371;
export function distanceKm(
  lat1: number,
  lng1: number,
  lat2: number,
  lng2: number
): number {
  const toRad = (d: number) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_KM * Math.asin(Math.sqrt(a));
}
