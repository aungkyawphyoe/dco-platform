"use client";

import { lookupLabel } from "@/i18n/format";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { useState } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { Button } from "@dco/ui/components/button";
import { Select } from "@dco/ui/components/select";
import { useUpdateVehicleStatus } from "@/lib/api/hooks";
import { lifecycleTransitions, type FleetVehicle } from "@/lib/api/types";


export function VehicleStatus({ vehicle, orgId, canManage }: {
  vehicle: FleetVehicle; orgId: string | null; canManage: boolean;
}) {
  const copy = useFleetCopy("vehicleStatus");
  const { statuses } = useFleetCopy("vehicleOptions");
  const label = (status: string) => lookupLabel(statuses, status) ?? status.replaceAll("_", " ").replace(/^./, (s) => s.toUpperCase());
  const [selected, setSelected] = useState("");
  const [reviewedStatus, setReviewedStatus] = useState(vehicle.status);
  const [error, setError] = useFleetMessageState("vehicleStatus", null);
  const [saved, setSaved] = useState(false);
  const mutation = useUpdateVehicleStatus(orgId);
  const queries = useQueryClient();
  const states = lifecycleTransitions[vehicle.lifecycle_template] ?? {};
  const next = (states[vehicle.status] ?? []).filter((status) => status !== "sold");

  async function save() {
    if (!selected || mutation.isPending || reviewedStatus !== vehicle.status) return;
    setError(null);
    setSaved(false);
    try {
      await mutation.mutateAsync({ vehicleId: vehicle.id, status: selected, expectedStatus: reviewedStatus });
      setSelected("");
      setSaved(true);
    } catch (cause) {
      setSelected("");
      setError(cause instanceof Error ? cause.message : { key: "couldNotSaveStatusRefreshAndChooseA" });
      await queries.invalidateQueries({ queryKey: ["fleet", "vehicles", orgId] });
    }
  }

  return (
    <section aria-labelledby="vehicle-status-title" className="rounded-lg border border-line-subtle bg-panel p-5">
      <h2 id="vehicle-status-title" className="font-display text-base font-semibold text-ink">{copy.vehicleStatus}</h2>
      <p className="mt-3 text-sm font-medium text-ink">{label(vehicle.status)}</p>
      <p className="mt-1 max-w-2xl text-sm text-ink-caption">{lookupLabel(copy.descriptions, vehicle.status) ?? copy.reviewThisVehicleSLifecycleBeforeMakingChanges}</p>
      {canManage && next.length > 0 && (
        <div className="mt-4 max-w-xl">
          <div className="flex flex-wrap items-end gap-3">
            <Select label={copy.changeStatus} placeholder={copy.chooseNextStatus} value={selected}
              options={next.map((status) => ({ value: status, label: label(status) }))}
              onChange={(value) => { setSelected(value); setReviewedStatus(vehicle.status); setError(null); setSaved(false); }}
              disabled={mutation.isPending} className="w-full" />
            <Button onClick={() => void save()} disabled={!selected || mutation.isPending || reviewedStatus !== vehicle.status}>
              {mutation.isPending ? copy.saving : copy.saveStatus}
            </Button>
          </div>
          {selected && <p className="mt-2 text-sm text-ink-caption">{lookupLabel(copy.descriptions, selected)}</p>}
        </div>
      )}
      {vehicle.lifecycle_template === "showroom" && vehicle.status === "reserved" && (
        <p className="mt-3 text-sm text-ink-caption">{copy.soldIsSetOnlyWhenTheBuyerHandover}</p>
      )}
      {selected && reviewedStatus !== vehicle.status && <p role="alert" className="mt-3 text-sm text-ink-caption">{copy.vehicleStatusChangedChooseTheNextStatusAgain}</p>}
      {error && <p role="alert" className="mt-3 text-sm text-danger">{error}</p>}
      {saved && <p role="status" className="mt-3 text-sm text-ink-caption">{copy.statusSaved}</p>}
      <details className="mt-4 border-t border-line-subtle pt-3">
        <summary className="cursor-pointer text-sm font-medium text-ink">{copy.whatEachStatusMeans}</summary>
        <dl className="mt-3 grid gap-3">
          {Object.keys(states).map((status) => (
            <div key={status} className="space-y-1">
              <dt className="text-sm font-medium text-ink">{label(status)}</dt>
              <dd className="max-w-2xl text-sm text-ink-caption">{lookupLabel(copy.descriptions, status)}</dd>
            </div>
          ))}
        </dl>
      </details>
    </section>
  );
}
