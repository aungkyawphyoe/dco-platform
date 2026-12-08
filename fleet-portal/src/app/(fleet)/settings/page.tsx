"use client";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import { useFleetCurrency } from "@/lib/api/currency";
import { CurrencySettings } from "@/components/currency/currency-settings";

import Link from "next/link";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { useLemons, useUpdateLemonThreshold } from "@/lib/api/hooks";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

export default function SettingsPage() {
  const copy = useFleetCopy("settings");
  const orgId = useOrgId();
  const currency = useFleetCurrency(orgId).data?.currency ?? "—";
  const role = useOrgRole();
  const isAdmin = role === "org_admin";
  const { data: lemons } = useLemons(orgId);
  const updateThreshold = useUpdateLemonThreshold(orgId);

  const [mode, setMode] = useState<"multiplier" | "absolute">("multiplier");
  const [value, setValue] = useState("1.5");
  const [message, setMessage] = useFleetMessageState("settings", null);
  const [error, setError] = useFleetMessageState("settings", null);

  async function onSaveThreshold() {
    setMessage(null);
    setError(null);
    const num = Number(value);
    if (!Number.isFinite(num) || num < 0) {
      setError({ key: "enterAValidNumber" });
      return;
    }
    try {
      await updateThreshold.mutateAsync(
        mode === "multiplier" ? { multiplier: num } : { absolute_cost_per_km: num },
      );
      setMessage({ key: "lemonThresholdUpdated" });
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "updateFailed" });
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="settings"
        title={copy.settings}
        description={copy.fleetCurrencyAndCostThresholds}
      />

      {(isAdmin || role === "org_manager") && <Card className="p-5">
        <Link href="/settings/integrations" className="rounded-sm font-semibold text-link underline underline-offset-4 focus-visible:outline-2 focus-visible:outline-focus">{copy.erpIntegrations}</Link>
        <p className="mt-1 text-sm text-ink-muted">{copy.apiReferenceForRecordedFleetExpenses}</p>
      </Card>}
      <div className="grid gap-6 lg:grid-cols-2">
        <Card className="flex flex-col">
          <SectionHeading title={copy.lemonThreshold} />
          <div className="flex flex-1 flex-col p-5">
            <p className="text-sm text-ink">
              {copy.currentThreshold}{" "}
              <span className="font-mono text-ink">
                {lemons ? formatMessage(copy.km, { value: String(lemons.threshold_cost_per_km.toFixed(3)), currency: String(currency) }) : "—"}
              </span>
            </p>
            <p className="mt-1 text-xs text-ink-caption">
              {copy.vehiclesAboveThisCostPerKilometreAreFlagged}
            </p>

            {isAdmin ? (
              <div className="mt-5 flex flex-col gap-3">
                <Select
                  label={copy.mode}
                  options={[
                    { value: "multiplier", label: copy.multiplierOfFleetAverage },
                    { value: "absolute", label: formatMessage(copy.absoluteKm, { currency: String(currency) }) },
                  ]}
                  value={mode}
                  onChange={(v) => setMode(v as "multiplier" | "absolute")}
                />
                <Input
                  label={mode === "multiplier" ? copy.multiplier : formatMessage(copy.costPerKm, { currency: String(currency) })}
                  type="number"
                  step={mode === "multiplier" ? "0.1" : "0.001"}
                  min={mode === "multiplier" ? 1 : 0}
                  value={value}
                  onChange={(e) => setValue(e.target.value)}
                />
                {message ? (
                  <p className="rounded-md bg-success-dim px-3 py-2 text-sm text-success">
                    {message}
                  </p>
                ) : null}
                {error ? (
                  <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
                ) : null}
                <Button
                  className="self-start"
                  size="sm"
                  disabled={updateThreshold.isPending}
                  onClick={() => void onSaveThreshold()}
                >
                  {updateThreshold.isPending ? copy.saving : copy.saveThreshold}
                </Button>
              </div>
            ) : (
              <p className="mt-5 text-sm text-ink-caption">
                {copy.onlyTheOrgAdminCanChangeTheLemon}
              </p>
            )}
          </div>
        </Card>
        <CurrencySettings />
      </div>
    </div>
  );
}
