"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import type { Dictionary } from "@/i18n/types";
import { useFleetCopy } from "@/i18n/context";
import { useId, useState } from "react";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { Input } from "@dco/ui/components/input";
import { useSaveReminder, useServiceCatalog, type SuggestedService } from "@/lib/api/hooks";
import { ServiceDialog } from "@/components/maintenance/service-dialog";
import type { VehiclePlanItem } from "@/lib/api/types";

type Selection = { suggestion?: SuggestedService; existing?: VehiclePlanItem };

export function ReminderSetup({ orgId, vehicleId, items, canManage }: {
  orgId: string | null;
  vehicleId: string;
  items: VehiclePlanItem[];
  canManage: boolean;
}) {
  const copy = useFleetCopy("reminderSetup");
  const common = useFleetCopy("common");
  const catalog = useServiceCatalog(orgId);
  const [search, setSearch] = useState("");
  const [picking, setPicking] = useState(false);
  const [selection, setSelection] = useState<Selection | null>(null);
  return (
    <Card className="p-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 className="font-display text-lg font-semibold">{copy.maintenanceReminders}</h2>
        {canManage && <div className="flex flex-wrap gap-2">
          <Button variant="secondary" onClick={() => setSelection({})}>{copy.createCustomServiceItem}</Button>
          <Button onClick={() => { setSearch(""); setPicking(true); }}>{copy.addSuggestedItem}</Button>
        </div>}
      </div>
      {items.length === 0 && <p className="mt-4 text-sm text-ink-caption">{copy.addTheServicesThisVehicleNeedsAndSet}</p>}
      <ul className="mt-4 divide-y divide-line-subtle">
        {items.map(item => (
          <li key={item.id} className="flex items-center justify-between gap-4 py-3">
            <div>
              <p className="font-medium">{item.name}{!item.enabled && copy.disabled}</p>
              <p className="text-sm text-ink-caption">
                {[item.next_due_on, item.next_due_mileage != null ? `${item.next_due_mileage.toLocaleString(undefined, { maximumFractionDigits: 0 })} km` : null].filter(Boolean).join(copy.dueTargetJoin)}
              </p>
            </div>
            {canManage && <Button variant="secondary" onClick={() => setSelection({ existing: item })}>{copy.edit}</Button>}
          </li>
        ))}
      </ul>
      {picking && <ServiceDialog title={copy.addSuggestedItem} description={copy.chooseAServiceThenSetTheDueTargets} onClose={() => setPicking(false)} footer={<Button variant="secondary" onClick={() => setPicking(false)}>{common.cancel}</Button>}>
        <Input autoFocus label={copy.searchServices} type="search" value={search} onChange={event => setSearch(event.target.value)} />
        {catalog.isLoading && <p>{copy.loadingServices}</p>}
        {catalog.error && <p role="alert">{copy.couldNotLoadServices}{" "}<button onClick={() => catalog.refetch()}>{copy.retry}</button></p>}
        <ul className="mt-4 divide-y divide-line overflow-hidden rounded-md border border-line">
          {catalog.data?.items.filter(item => item.name.toLowerCase().includes(search.trim().toLowerCase())).map(suggestion => (
            <li key={suggestion.catalog_key}>
              <button className="flex w-full items-center justify-between gap-4 px-4 py-3 text-left hover:bg-skeleton focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus"
                onClick={() => {
                  const existing = items.find(item => item.enabled && item.catalog_key === suggestion.catalog_key);
                  setPicking(false);
                  setSelection({ suggestion, existing });
                }}>
                  <span className="flex items-center gap-2 font-medium">
                    {suggestion.name}
                    {items.some(item => item.enabled && item.catalog_key === suggestion.catalog_key) && (
                      <svg role="img" aria-label={copy.alreadySetUp} viewBox="0 0 24 24" className="h-5 w-5 shrink-0 text-success" fill="currentColor">
                        <path fillRule="evenodd" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm4.7 6.3a1 1 0 0 1 0 1.4l-5 5a1 1 0 0 1-1.4 0l-3-3a1 1 0 1 1 1.4-1.4l2.3 2.3 4.3-4.3a1 1 0 0 1 1.4 0Z" clipRule="evenodd" />
                      </svg>
                    )}
                  </span>
                  <span className="shrink-0 text-xs text-ink-caption">{items.some(item => item.enabled && item.catalog_key === suggestion.catalog_key) ? copy.editReminder : copy.setReminder}</span>
                </button>
            </li>
          ))}
        </ul>
        {catalog.data && !catalog.data.items.some(item => item.name.toLowerCase().includes(search.trim().toLowerCase())) && <p className="mt-4 text-sm text-ink-caption">{copy.noServicesMatchYourSearchTryAnotherName}</p>}
      </ServiceDialog>}
      {selection && <ReminderForm key={selection.existing?.id ?? selection.suggestion?.catalog_key ?? "custom"}
        orgId={orgId} vehicleId={vehicleId} selection={selection} onClose={() => setSelection(null)} />}
    </Card>
  );
}

function ReminderForm({ orgId, vehicleId, selection, onClose }: {
  orgId: string | null;
  vehicleId: string;
  selection: Selection;
  onClose: () => void;
}) {
  const copy = useFleetCopy("reminderSetup");
  const common = useFleetCopy("common");
  const formId = useId();
  const item = selection.existing;
  const [id] = useState(() => item?.id ?? crypto.randomUUID());
  const [name, setName] = useState(item?.name ?? selection.suggestion?.name ?? "");
  const [date, setDate] = useState(item?.next_due_on ?? "");
  const [mileage, setMileage] = useState(item?.next_due_mileage?.toFixed(0) ?? "");
  const [days, setDays] = useState(item?.time_count?.toString() ?? item?.interval_days?.toString() ?? "");
  const [timeUnit, setTimeUnit] = useState<"days" | "months" | "years">(item?.time_unit ?? (item?.interval_days ? "days" : "months"));
  const [recurring, setRecurring] = useState(item ? Boolean(item.time_count || item.interval_days || item.interval_distance) : true);
  const [notes, setNotes] = useState(item?.notes ?? "");
  const [distance, setDistance] = useState(item?.interval_distance?.toFixed(0) ?? "");
  const [enabled, setEnabled] = useState(item?.enabled ?? true);
  const [error, setError] = useFleetMessageState("reminderSetup", null);
  type Fields = "date" | "mileage" | "days" | "distance";
  type FieldError = keyof Dictionary["reminderSetup"];
  const [fieldErrors, setFieldErrors] = useState<Partial<Record<Fields, FieldError>>>({});
  const fieldError = (field: Fields) => {
    const key = fieldErrors[field];
    return key ? copy[key] : undefined;
  };
  const save = useSaveReminder(orgId, vehicleId);

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    const errors: Partial<Record<Fields, FieldError>> = {};
    if (!date && !mileage) {
      errors.date = errors.mileage = "enterADueDateOrOdometerReading";
    }
    if (recurring && date && (!days.trim() || Number(days) < 1)) {
      errors.days = "enterARepeatTimeOfAtLeast1";
    }
    if (recurring && mileage && (!distance.trim() || Number(distance) <= 0)) {
      errors.distance = "enterARepeatDistanceGreaterThanZero";
    }
    setFieldErrors(errors);
    if (Object.keys(errors).length) return;
    setError(null);
    try {
      await save.mutateAsync({ editing: Boolean(item), body: {
        id, name: name.trim(), catalog_key: item?.catalog_key ?? selection.suggestion?.catalog_key ?? null,
        next_due_on: date || null, next_due_mileage: mileage ? Number(mileage) : null,
        time_count: recurring && date && days ? Number(days) : null, time_unit: recurring && date && days ? timeUnit : null,
        warning_days: date ? item?.warning_days ?? 30 : null,
        warning_distance: mileage ? item?.warning_distance ?? 500 : null,
        interval_days: null, interval_distance: recurring && mileage && distance ? Number(distance) : null, enabled, notes: notes.trim() || null,
      }});
      onClose();
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : { key: "couldNotSaveReminderPleaseRetry" });
    }
  }

  return <ServiceDialog title={item ? copy.editReminder : copy.createReminder} description={copy.setADueDateAnOdometerTargetOr}
    onClose={onClose} busy={save.isPending} footer={<>
      <Button variant="secondary" disabled={save.isPending} onClick={onClose}>{common.cancel}</Button>
      <Button type="submit" form={formId} disabled={save.isPending}>{save.isPending ? copy.saving : copy.saveReminder}</Button>
    </>}>
    <form id={formId} onSubmit={submit} className="flex flex-col gap-4">
      <Input label={copy.serviceName} required maxLength={80} value={name} onChange={event => setName(event.target.value)} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Input label={copy.nextDueDate} type="date" error={fieldError("date")} value={date} onChange={event => { setDate(event.target.value); setFieldErrors({}); }} />
        <Input label={copy.nextDueOdometerKm} type="number" min={0} step={1} error={fieldError("mileage")} value={mileage} onChange={event => { setMileage(event.target.value); setFieldErrors({}); }} />
      </div>
      <label className="flex items-center gap-2"><input type="checkbox" checked={recurring} onChange={event => setRecurring(event.target.checked)} />{copy.recurring}</label>
      {recurring && (date || mileage) && <div className="grid gap-4 sm:grid-cols-2">
        {date && <div className="grid grid-cols-2 items-end gap-3">
          <Input label={copy.repeatEvery} type="number" min={1} step={1} error={fieldError("days")} value={days} onChange={event => { setDays(event.target.value); setFieldErrors(previous => ({ ...previous, days: undefined })); }} />
          <label className="flex flex-col gap-1.5 text-xs font-medium text-ink-caption">{copy.timeUnit}
            <select className="h-11 rounded-md border border-line-strong bg-field px-3 text-sm text-ink focus-visible:outline-2 focus-visible:outline-focus" value={timeUnit} onChange={event => setTimeUnit(event.target.value as typeof timeUnit)}>
              {timeUnit === "days" && <option value="days" disabled>{copy.daysExisting}</option>}
              <option value="months">{copy.months}</option><option value="years">{copy.years}</option>
            </select>
          </label>
        </div>}
        {mileage && <Input label={copy.repeatDistanceKm} type="number" min={1} step={1} error={fieldError("distance")} value={distance} onChange={event => { setDistance(event.target.value); setFieldErrors(previous => ({ ...previous, distance: undefined })); }} />}
      </div>}
      <label className="flex flex-col gap-1.5 text-xs font-medium text-ink-caption">{copy.note}
        <textarea className="min-h-24 rounded-md border border-line-strong bg-field p-3 text-sm text-ink focus-visible:outline-2 focus-visible:outline-focus" rows={3} maxLength={4000} value={notes} onChange={event => setNotes(event.target.value)} />
      </label>
      <label className="flex items-center gap-2"><input type="checkbox" checked={enabled} onChange={event => setEnabled(event.target.checked)} />{copy.active}</label>
      {error && <p role="alert" className="text-danger">{error}</p>}
    </form>
  </ServiceDialog>;
}
