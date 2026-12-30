"use client";

import { AuditLog } from "@dco/ui/components/audit-log";
import { auditCopy } from "@dco/ui/lib/audit";
import { apiGet } from "@/lib/api/client";
import { useSession } from "@/lib/auth/session-context";

export default function AuditLogPage() {
  const { user } = useSession();
  if (user?.role !== "admin") return <p role="alert">{auditCopy.denied}</p>;
  return <AuditLog key={user.id} path="/admin/audit-events" get={apiGet} />;
}
