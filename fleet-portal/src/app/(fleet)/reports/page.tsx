"use client";

import { formatMessage } from "@/i18n/format";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { downloadReport } from "@/lib/api/hooks";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";


export default function ReportsPage() {
  const copy = useFleetCopy("reports");
  const reports = [
    {
      type: "vehicles" as const,
      title: copy.vehicleInventory,
      description: copy.fullInventoryListWithLifecycleStatusPlateAnd,
    },
    {
      type: "fleet" as const,
      title: copy.fleetCostReport,
      description: copy.perVehicleTcoDistanceDrivenAndCostPer,
    },
    {
      type: "lemons" as const,
      title: copy.lemonFlags,
      description: copy.vehiclesCurrentlyAboveTheOrganizationLemonThreshold,
    },
  ];
  const orgId = useOrgId();
  const role = useOrgRole();
  const canExport = role === "org_admin" || role === "org_manager";
  const [pending, setPending] = useState<string | null>(null);
  const [error, setError] = useFleetMessageState("reports", null);

  async function onExport(type: "vehicles" | "fleet" | "lemons") {
    if (!orgId) return;
    setPending(type);
    setError(null);
    try {
      await downloadReport(orgId, type);
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "exportFailed" });
    } finally {
      setPending(null);
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="reports"
        title={copy.reports}
        meta={canExport ? formatMessage(copy.exportsAvailable, { length: String(reports.length) }) : undefined}
        description={copy.csvExportsForInventoryCostAnalysisAndLemon}
      />

      {error ? <Card className="p-4 text-sm text-danger">{error}</Card> : null}

      {!canExport ? (
        <Card className="p-4 text-sm text-ink-caption">
          {copy.exportsRequireOrgAdminOrManagerRole}
        </Card>
      ) : null}

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-3">
        {reports.map((report) => (
          <Card key={report.type} className="flex flex-col p-5">
            <h2 className="font-display text-base font-semibold text-ink">{report.title}</h2>
            <p className="mt-2 flex-1 text-sm text-ink-muted">{report.description}</p>
            <div className="mt-4 flex items-center justify-between">
              <span className="text-xs text-ink-caption">{copy.csv}</span>
              <Button
                size="sm"
                disabled={!canExport || pending !== null}
                onClick={() => void onExport(report.type)}
              >
                {pending === report.type ? copy.exporting : copy.download}
              </Button>
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}
