export const views = ["all", "incidents", "repairs", "history"] as const;
export type InboxView = typeof views[number];

const uuid = /^[a-f\d]{8}-[a-f\d]{4}-[a-f\d]{4}-[a-f\d]{4}-[a-f\d]{12}$/i;

export function inboxFilters(params: URLSearchParams, hash: string) {
  const order = hash.startsWith("#order-") ? hash.slice(7) : "";
  const orderId = uuid.test(order) ? order : null;
  const selected = params.get("incident");
  const incidentId = selected && uuid.test(selected) ? selected : null;
  const view = views.find(view => view === params.get("view")) ?? "all";
  const page = Number(params.get("page"));
  return {
    view: orderId ? "repairs" as const : view,
    incidentId, orderId,
    page: !orderId && Number.isInteger(page) && page > 0 && page <= 100000 ? page : 1,
    search: orderId ? "" : params.get("q")?.trim() ?? "",
    vehicleId: params.get("vehicle")?.toLowerCase() || null,
  };
}

export function inboxQuery(filters: ReturnType<typeof inboxFilters>) {
  const { view, page, search, vehicleId, orderId } = filters;
  const query = new URLSearchParams({ view, page: String(page) });
  if (vehicleId) query.set("vehicle_id", vehicleId);
  if (search) query.set("q", search);
  if (orderId) query.set("order_id", orderId);
  return query.toString();
}

export function inboxHref(params: URLSearchParams, changes: {
  view?: InboxView; q?: string; vehicle?: string | null; page?: number; incident?: string | null;
}) {
  const next = new URLSearchParams(params);
  if ("view" in changes || "q" in changes || "vehicle" in changes) next.delete("page");
  for (const [key, value] of Object.entries(changes)) {
    if (!value || (key === "view" && value === "all") || (key === "page" && value === 1)) next.delete(key);
    else next.set(key, String(value));
  }
  return next.size ? `/work-orders?${next}` : "/work-orders";
}
