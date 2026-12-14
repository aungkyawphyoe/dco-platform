export type RoutePoint = { lat: number; lng: number; stop_id?: string };

export function splitPath(path: RoutePoint[] = []) {
  const legs: Record<string, string> = {};
  let lines: string[] = [];
  for (const point of path) {
    lines.push(`${point.lat}, ${point.lng}`);
    if (point.stop_id) {
      legs[point.stop_id] = lines.join("\n");
      lines = [];
    }
  }
  return legs;
}

const decimal = /^[+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?$/i;
type Result = { path?: RoutePoint[]; error?: never } |
  { error: "invalidCoordinate" | "missingLeg" | "repeatPoint" | "pointLimit" | "shortPath"; stop: number; line: number; path?: never };

export function parsePath(stops: { id: string }[], legs: Record<string, string>): Result {
  if (!stops.some(stop => legs[stop.id]?.trim())) return {};
  const path: RoutePoint[] = [];
  for (const [i, stop] of stops.entries()) {
    const rows = (legs[stop.id] ?? "").split("\n");
    const start = path.length;
    for (const [j, row] of rows.entries()) {
      if (!row.trim()) continue;
      const position = { stop: i + 1, line: j + 1 };
      const pair = row.split(",").map(part => part.trim());
      const [lat, lng] = pair.map(Number);
      if (pair.length !== 2 || !pair.every(part => decimal.test(part)) || Math.abs(lat) > 90 || Math.abs(lng) > 180) {
        return { error: "invalidCoordinate", ...position };
      }
      const previous = path.at(-1);
      if (previous && previous.lat === lat && (Math.abs(lat) === 90 || (previous.lng - lng) % 360 === 0)) {
        return { error: "repeatPoint", ...position };
      }
      if (path.length >= 4096) return { error: "pointLimit", ...position };
      path.push({ lat, lng });
    }
    if (path.length === start) return { error: "missingLeg", stop: i + 1, line: 1 };
    path[path.length - 1].stop_id = stop.id;
  }
  if (path.length < 2) return { error: "shortPath", stop: 1, line: 1 };
  return { path };
}

// North-up local projection. Unwrap longitudes so a dateline crossing stays short.
export function projectPath(path: RoutePoint[]) {
  const latitudes = path.map(p => p.lat);
  const south = Math.min(...latitudes), north = Math.max(...latitudes);
  const ratio = Math.cos((north + south) * Math.PI / 360);
  let longitude = path[0].lng;
  const xs = path.map((p, index) => {
    if (index) longitude += ((p.lng - path[index - 1].lng + 540) % 360) - 180;
    return longitude * ratio;
  });
  const left = Math.min(...xs), right = Math.max(...xs);
  const scale = Math.min(432 / (right - left), 192 / (north - south));
  return path.map((p, i) => ({
    x: 240 + (xs[i] - (left + right) / 2) * scale,
    y: 120 - (p.lat - (south + north) / 2) * scale,
    stopId: p.stop_id,
  }));
}
