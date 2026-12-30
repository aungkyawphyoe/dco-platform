"use client";

import { AuditLog } from "@dco/ui/components/audit-log";
import { FleetGuideButton } from "@/components/guides/fleet-guide-header";
import { useFleetCopy } from "@/i18n/context";
import { apiGet } from "@/lib/api/client";
import { useSession } from "@/lib/auth/session-context";

export default function AuditLogPage() {
  const { org, user } = useSession();
  const copy = useFleetCopy("auditLog");
  const organization = org?.organization;
  if (!user || !org?.fleet_access || organization?.role !== "org_admin" || organization.status !== "active") {
    return <p role="alert">{copy.denied}</p>;
  }
  return (
    <AuditLog fleet key={`${user.id}/${organization.id}`} path={`/organizations/${organization.id}/audit-events`}
      get={apiGet} copy={copy} guide={<FleetGuideButton guide="auditLog" title={copy.title} />} />
  );
}
