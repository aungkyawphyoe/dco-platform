export const auditSources = ["Admin", "Fleet Portal", "Mobile", "Workshop", "Integration", "System", "Unknown"] as const;

export type AuditEntry = {
  id: string;
  at: string;
  username: string | null;
  role: string | null;
  source: typeof auditSources[number];
  action: string;
  itemType: string;
  itemId: string;
  itemLabel: string;
  vehicle: { id: string; name: string; licensePlate: string } | null;
  summary: string;
};

export type AuditDetail = AuditEntry & {
  changes: { field: string; before: string | null; after: string | null }[];
  reason?: string | null;
  occurredAt?: string | null;
  operationId: string | null;
  related: AuditEntry[];
};

export type AuditPage = { items: AuditEntry[]; nextCursor: string | null; earliestAt: string | null };

export const blankFilters = { from: "", to: "", username: "", source: "", action: "", itemType: "", search: "" };
export type AuditFilters = typeof blankFilters;

export function auditQuery(filters: AuditFilters, cursor?: string) {
  const query = new URLSearchParams();
  for (const [key, input] of Object.entries(filters)) {
    const value = input.trim();
    if (!value) continue;
    if (key === "from" || key === "to") {
      const date = new Date(value + "T00:00:00Z");
      if (key === "to") date.setUTCDate(date.getUTCDate() + 1);
      query.set(key, date.toISOString());
    } else {
      query.set(key, value);
    }
  }
  if (cursor) query.set("cursor", cursor);
  return query.toString();
}

export function accessLost(error: unknown) {
  return error instanceof Error && "status" in error && [401, 403].includes(Number(error.status));
}

export const auditCopy = {
  title: "Audit Log",
  description: "Review changes to accounts, organizations, and platform settings.",
  refresh: "Refresh", updated: "Last updated", loading: "Loading…",
  from: "From (UTC)", to: "To (UTC)", search: "Account or organization",
  username: "Username", role: "Role", vehicle: "Vehicle and plate", action: "Action",
  item: "Item", itemType: "Item type", source: "Source", allSources: "All sources",
  filters: "More filters", fewer: "Fewer filters", apply: "Apply", clear: "Clear filters",
  time: "Time (UTC)", detail: "Detail", earlier: "Verified history since",
  partial: "Coverage varies for older entries.",
  noData: "No changes recorded yet", emptyHint: "Select Refresh after a change to see it here.",
  noMatches: "No matching changes", matchesHint: "Try a wider date range or clear the filters.",
  error: "Could not load the audit log.", retry: "Retry", denied: "Administrator access required.",
  newer: "Newer", older: "Older", page: "Page", close: "Close", missing: "Not recorded",
  hidden: "Hidden", cleared: "Cleared", na: "N/A", changes: "Changes", field: "Field",
  before: "Before", after: "After", related: "Related changes", eventId: "Event ID",
  itemId: "Item ID", operationId: "Operation ID", reason: "Reason", deviceTime: "Device time (UTC)",
  admin: "System admin", org_admin: "Fleet admin", org_manager: "Manager",
  org_mechanic: "Mechanic", org_driver: "Driver",
  created: "Created", updatedAction: "Updated", deleted: "Deleted", archived: "Archived",
  assigned: "Assigned", revoked: "Revoked", approved: "Approved", suspended: "Suspended",
  reactivated: "Reactivated", published: "Published",
  activated: "Activated",
  closed: "Closed",
  reopened: "Reopened",
  completed: "Completed",
  reported: "Reported",
  reviewed: "Reviewed",
  rejected: "Rejected",
  removed: "Removed",
  linkedRepair: "Linked repair",
  createdRepair: "Created repair",
  renewed: "Renewed",
  reassigned: "Reassigned",
  resetPassword: "Reset password",
  rotatedKey: "Rotated key",
  retiredKey: "Retired key",
  unavailable: "This entry is no longer available. Close the detail panel and refresh the log.",
  refreshError: "Could not update the log. The last successful results are still shown.",
  mobile: "Mobile", workshop: "Workshop", integration: "Integration", system: "System", fleet: "Fleet Portal", platform: "Admin",
};

export type AuditCopy = typeof auditCopy;

export function sourceName(source: AuditEntry["source"], copy: AuditCopy) {
  return { "Fleet Portal": copy.fleet, Admin: copy.platform, Mobile: copy.mobile, Workshop: copy.workshop,
    System: copy.system, Integration: copy.integration, Unknown: copy.missing }[source] ?? copy.missing;
}

export function actionNames(copy: AuditCopy): Record<string, string> {
  return {
    Created: copy.created, Updated: copy.updatedAction, Deleted: copy.deleted, Archived: copy.archived,
    Assigned: copy.assigned, Revoked: copy.revoked, Approved: copy.approved, Suspended: copy.suspended,
    Reactivated: copy.reactivated, Published: copy.published,
    "Activated": copy.activated,
    "Closed": copy.closed,
    "Reopened": copy.reopened,
    "Completed": copy.completed,
    "Reported": copy.reported,
    "Reviewed": copy.reviewed,
    "Rejected": copy.rejected,
    "Removed": copy.removed,
    "Linked repair": copy.linkedRepair,
    "Created repair": copy.createdRepair,
    "Renewed": copy.renewed,
    "Reassigned": copy.reassigned,
    "Reset password": copy.resetPassword,
    "Rotated key": copy.rotatedKey,
    "Retired key": copy.retiredKey,
  };
}

export function actionName(action: string, copy: AuditCopy) {
  const names = actionNames(copy);
  return Object.hasOwn(names, action) ? names[action] : action;
}

export function itemName(entry: AuditEntry) {
  return entry.itemLabel.startsWith(entry.itemType + " ") || entry.itemLabel === entry.itemType
    ? entry.itemLabel : `${entry.itemType} · ${entry.itemLabel}`;
}

export function missingVehicle(entry: AuditEntry, copy: AuditCopy) {
  return entry.source === "Unknown" && ["Work order", "Incident", "Document"].includes(entry.itemType)
    ? copy.missing : copy.na;
}

export function roleName(role: string | null, copy: AuditCopy) {
  switch (role) {
    case "admin": case "System admin": return copy.admin;
    case "workshop": return copy.workshop;
    case "org_admin": case "Fleet admin": return copy.org_admin;
    case "org_mechanic": case "Mechanic": return copy.org_mechanic;
    case "org_manager": case "Manager": return copy.org_manager;
    case "org_driver": case "Driver": return copy.org_driver;
    default: return role || copy.missing;
  }
}

export function changeValue(value: string | null, action: string, side: "before" | "after", copy: AuditCopy) {
  if (value === "Hidden") return copy.hidden;
  if (value === "Not recorded") return copy.missing;
  if (value !== null && value !== "") return value;
  if (side === "before" || action === "Deleted" || action === "Removed") return copy.na;
  return action === "Created" ? copy.na : copy.cleared;
}
