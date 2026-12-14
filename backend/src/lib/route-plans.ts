import { z } from "zod";

export const uuid = z.string().uuid();
const text = (size: number) => z.string().trim().min(1).max(size);
export const dateTime = z.string().datetime({ offset: true });
export const planInput = z.object({
  name: text(160),
  path: z.array(z.object({
    lat: z.number().finite().min(-90).max(90),
    lng: z.number().finite().min(-180).max(180),
    stop_id: uuid.optional(),
  }).strict()).min(2).max(4096).optional(),
  stops: z.array(z.object({ id: uuid, name: text(160), address: text(300).nullish() })).min(1).max(100)
    .refine(stops => new Set(stops.map(stop => stop.id)).size === stops.length, "Each stop needs a unique ID"),
  expected_distance_km: z.number().finite().positive().max(100000),
  expected_duration_min: z.number().int().positive().max(10080).nullish(),
  energy_budget: z.object({ amount: z.number().finite().nonnegative().max(1e12), currency: z.string().regex(/^[A-Z]{3}$/) }).nullish(),
  expected_energy: z.object({ quantity: z.number().finite().positive().max(100000), unit: z.enum(["L", "kWh"]) }).nullish(),
  distance_alert_percent: z.number().finite().min(0).max(1000).nullish(),
  energy_alert_percent: z.number().finite().min(0).max(1000).nullish(),
}).superRefine(({ path, stops }, ctx) => {
  if (!path) return; // Drafts and previously published stops-only runs.
  const markers = path.flatMap(point => point.stop_id ? [point.stop_id] : []);
  if (markers.length !== stops.length || markers.some((id, i) => id !== stops[i].id) || !path.at(-1)?.stop_id) {
    ctx.addIssue({ code: "custom", path: ["path"], message: "Mark each stop in order and end at the destination" });
  }
  for (let i = 1; i < path.length; i++) {
    const previous = path[i - 1], point = path[i];
    if (previous.lat === point.lat && (Math.abs(previous.lat) === 90 || (previous.lng - point.lng) % 360 === 0)) {
      ctx.addIssue({ code: "custom", path: ["path", i], message: "Consecutive points must differ" });
      break;
    }
  }
});
export type RoutePlan = z.infer<typeof planInput>;

export const routeAction = z.discriminatedUnion("kind", [
  z.object({ kind: z.literal("start") }),
  z.object({ kind: z.literal("stop"), stop_id: uuid, state: z.enum(["arrived", "completed", "skipped"]), reason: text(500).optional() }),
  z.object({ kind: z.literal("finish") }),
  z.object({ kind: z.literal("inspection"), inspection_id: uuid }),
]).superRefine((action, context) => {
  if (action.kind === "stop" && action.state === "skipped" && !action.reason) {
    context.addIssue({ code: "custom", message: "Enter a reason for the skipped stop" });
  }
});
export const routeEventInput = z.object({
  id: uuid, revision: z.number().int().positive(), event_at: dateTime, action: routeAction,
});
