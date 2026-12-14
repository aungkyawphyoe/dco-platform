"use client";

import { Suspense, useEffect } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { useUnifiedInbox } from "@/app/providers";
import { inboxHref } from "@/lib/work-order-inbox";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { useFleetCopy } from "@/i18n/context";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Incidents } from "./incident-workspace";

function RedirectIncident() {
  const router = useRouter();
  const params = useSearchParams();
  useEffect(() => {
    router.replace(inboxHref(params, { view: "incidents" }));
  }, [router, params]);
  return <SkeletonTable rows={3} cols={5} />;
}

export default function IncidentsPage() {
  const copy = useFleetCopy("incidents");
  const org = useOrgId();
  const role = useOrgRole();
  if (useUnifiedInbox()) return <Suspense><RedirectIncident /></Suspense>;
  if (!org || !role || !["org_admin", "org_manager", "org_mechanic"].includes(role)) {
    return <FleetGuideHeader guide="incidents" title={copy.incidents} description={copy.fleetStaffAccessIsRequired} />;
  }
  return <Suspense fallback={<SkeletonTable rows={3} cols={5} />}><Incidents key={org} org={org} manage={role !== "org_mechanic"} /></Suspense>;
}
