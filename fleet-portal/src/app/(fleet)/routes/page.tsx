"use client";

import { parsePath, splitPath, type RoutePoint } from "@/lib/route-path";
import { PathPreview } from "./path-preview";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage, lookupLabel } from "@/i18n/format";
import { useState, type FormEvent } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { EmptyState } from "@dco/ui/components/empty-state";
import { FleetModal } from "@/components/layout/fleet-modal";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { useMembers, useVehicles } from "@/lib/api/hooks";
import { apiGet, apiPatch, apiPost } from "@/lib/api/client";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

type Stop = { id: string; name: string; address?: string | null };
type Plan = {
  name: string; stops: Stop[]; path?: RoutePoint[]; expected_distance_km: number;
  expected_duration_min?: number | null;
  energy_budget?: { amount: number; currency: string } | null;
  expected_energy?: { quantity: number; unit: "L" | "kWh" } | null;
  distance_alert_percent?: number | null; energy_alert_percent?: number | null;
};
type Template = { id: string; revision: number; plan: Plan; archived: boolean };
type RouteEvent = { id: string; status: string; event_at: string; actor_id: string;
  action: { kind: string; stop_id?: string; state?: string; reason?: string; inspection_id?: string } };
type Metrics = {
  gps_distance_km: number | null; gps_complete: boolean;
  currency: string | null; distance_km: number | null; distance_variance_km: number | null;
  distance_variance_percent: number | null; recorded_spend: number | null; recorded_spend_per_km: number | null;
  estimated_operating_cost: number | null; estimated_cost_per_km: number | null;
  estimated_energy: number | null; energy_unit: string | null; energy_variance_percent: number | null;
  cross_currency_records: number; alerts: string[];
  linked_costs: { source_id: string; kind: string; category: string; amount: number; currency: string }[];
};
type Run = { id: string; revision: number; driver_id: string; vehicle_id: string; state: string;
  scheduled_at: string; plan: Plan; events: RouteEvent[]; metrics: Metrics };
type List<T> = { items: T[]; has_more: boolean; timezone?: string };
const format = new Intl.NumberFormat(undefined, { maximumFractionDigits: 2 });
const formatMetric = (unavailable: string, value: number | null, unit: string) => value == null ? unavailable : `${format.format(value)} ${unit}`;

export default function FleetRoutesPage() {
  const copy = useFleetCopy("routes");
  const org = useOrgId();
  const role = useOrgRole();
  if (!org || (role !== "org_admin" && role !== "org_manager")) {
    return <FleetGuideHeader title={copy.routes} guide="routes" description={copy.fleetAdminOrManagerAccessIsRequired} />;
  }
  return <Workspace key={org} org={org} />;
}

function Workspace({ org }: { org: string }) {
  const copy = useFleetCopy("routes");
  const words = (value: string) => lookupLabel(copy.labels, value) ?? value.replaceAll("_", " ");
  const routeTabs = [
    { id: "templates", label: copy.routeTemplates },
    { id: "runs", label: copy.publishedRuns },
  ] as const;
  const [tab, setTab] = useState<(typeof routeTabs)[number]["id"]>("templates");
  const [templatePage, setTemplatePage] = useState(1);
  const [runPage, setRunPage] = useState(1);
  const [editing, setEditing] = useState<Template | "new" | null>(null);
  const [publishing, setPublishing] = useState<Template | null>(null);
  const [selectedRun, setSelectedRun] = useState<string | null>(null);
  const [notice, setNotice] = useFleetMessageState("routes", "");
  const [reassigning, setReassigning] = useState<Run | null>(null);
  const [draftId, setDraftId] = useState("");
  const queryClient = useQueryClient();
  const base = `/organizations/${org}`;
  const templates = useQuery({ queryKey: ["routes", org, "templates", templatePage],
    queryFn: () => apiGet<List<Template>>(`${base}/route-templates?page=${templatePage}`) });
  const runs = useQuery({ queryKey: ["routes", org, "runs", runPage],
    queryFn: () => apiGet<List<Run>>(`${base}/route-runs?page=${runPage}`) });
  const vehicles = useVehicles(org);
  const members = useMembers(org);
  const drivers = (members.data?.items ?? []).filter(member => member.role === "org_driver")
    .map(member => ({ value: member.user_id, label: member.display_name || member.email || copy.driver }));
  const vehicleOptions = (vehicles.data?.items ?? []).map(vehicle => ({ value: vehicle.id, label: vehicle.name }));
  const timezone = runs.data?.timezone ?? "UTC";
  const timestamp = new Intl.DateTimeFormat(undefined, { dateStyle: "medium", timeStyle: "short", timeZone: timezone });
  const activeRun = runs.data?.items.find(run => run.id === selectedRun);
  const save = useMutation({
    mutationFn: (input: { path: string; method: "POST" | "PATCH"; body: Record<string, unknown> }) =>
      input.method === "POST" ? apiPost(input.path, input.body) : apiPatch(input.path, input.body),
    onSuccess: async () => {
      setNotice({ key: "saved" });
      setEditing(null);
      setPublishing(null);
      setReassigning(null);
      await queryClient.invalidateQueries({ queryKey: ["routes", org] });
    },
    onError: error => setNotice(error instanceof Error ? error.message : { key: "unableToSaveRoute" }),
  });
  function mutate(path: string, method: "POST" | "PATCH", body: Record<string, unknown>) {
    setNotice("");
    save.mutate({ path: `${base}${path}`, method, body });
  }
  const dialogOpen = editing !== null || publishing !== null || reassigning !== null;
  function openDialog(open: () => void) {
    setNotice("");
    open();
  }
  const closeDialog = (close: () => void) => () => {
    if (!save.isPending) {
      setNotice("");
      close();
    }
  };
  const failure = save.isError ? notice : "";
  const pageControls = (value: number, set: (value: number) => void, more?: boolean) =>
    <div className="flex flex-wrap justify-end gap-2 border-t border-line-subtle px-5 py-3">
      <Button variant="secondary" disabled={value === 1} onClick={() => set(value - 1)}>{copy.previous}</Button>
      <Button variant="secondary" disabled={!more} onClick={() => set(value + 1)}>{copy.next}</Button>
    </div>;
  return <div className="space-y-5">
    <FleetGuideHeader title={copy.routes} guide="routes" description={copy.publishRepeatableRoutesAndReviewTripStopAnd}
      actions={tab === "templates" && <Button onClick={() => openDialog(() => {
        setDraftId(crypto.randomUUID());
        setEditing("new");
      })}>{copy.newTemplate}</Button>}
    />
    {!dialogOpen && notice && <p role={save.isError ? "alert" : "status"} className="text-sm text-ink">{notice}</p>}
    <div role="tablist" aria-label={copy.routes} className="flex gap-6 border-b border-line">
      {routeTabs.map(({ id, label }, index) => (
        <button key={id} type="button" role="tab" id={`routes-${id}-tab`}
          aria-controls={`routes-${id}-panel`} aria-selected={tab === id} tabIndex={tab === id ? 0 : -1}
          onClick={() => setTab(id)}
          onKeyDown={event => {
            if (!["ArrowLeft", "ArrowRight", "Home", "End"].includes(event.key)) return;
            event.preventDefault();
            const next = routeTabs[event.key === "Home" ? 0 : event.key === "End" ? 1 : 1 - index].id;
            setTab(next);
            document.getElementById(`routes-${next}-tab`)?.focus();
          }}
          className={`border-b-2 px-1 pb-3 font-display text-sm font-semibold focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-focus ${tab === id ? "border-ink text-ink" : "border-transparent text-ink-caption hover:text-ink"}`}
        >{label}</button>
      ))}
    </div>
    <section role="tabpanel" id="routes-templates-panel" aria-labelledby="routes-templates-tab"
      hidden={tab !== "templates"} className="space-y-3">
      <Card>
        <SectionHeading title={copy.routeTemplates} />
        {templates.isPending && <div className="p-5" role="status" aria-label={copy.loadingTemplates}><SkeletonTable rows={3} cols={3} /></div>}
        {templates.isError && <div className="p-5"><Button variant="secondary" onClick={() => void templates.refetch()}>{copy.retryLoadingTemplates}</Button></div>}
        {templates.data?.items.length === 0 && <EmptyState title={copy.noRouteTemplates} description={copy.chooseNewTemplateToEnterTheStopsAnd} />}
        {templates.data?.items.map(template => <div key={template.id} className="flex flex-wrap items-center justify-between gap-3 border-b border-line-subtle px-5 py-4 last:border-0">
          <div><p className="font-semibold">{template.plan.name}</p><p className="text-sm text-ink-caption">
            {format.format(template.plan.expected_distance_km)}{" "}{formatMessage(copy.kmStops, { length: String(template.plan.stops.length ?? "") })}
             · {template.plan.path ? copy.destination + " · " + template.plan.stops.at(-1)?.name : copy.draftPath}
            {template.archived ? copy.archived : ""}</p></div>
          <div className="flex flex-wrap gap-2">
            <Button variant="secondary" onClick={() => openDialog(() => setEditing(template))}>{copy.edit}</Button>
            <Button variant="secondary" disabled={save.isPending} onClick={() => mutate(`/route-templates/${template.id}`, "PATCH",
              { revision: template.revision, archived: !template.archived })}>{template.archived ? copy.restore : copy.archive}</Button>
            {!template.archived && template.plan.path && <Button onClick={() => openDialog(() => { setDraftId(crypto.randomUUID()); setPublishing(template); })}>{copy.publish}</Button>}
          </div>
        </div>)}
        {(templatePage > 1 || templates.data?.has_more) && pageControls(templatePage, setTemplatePage, templates.data?.has_more)}
      </Card>
    </section>
    <section role="tabpanel" id="routes-runs-panel" aria-labelledby="routes-runs-tab"
      hidden={tab !== "runs"} className="space-y-3">
      <Card>
        <SectionHeading title={copy.publishedRuns}>
          {runs.data && runs.data.items.length > 0 && <span className="text-sm text-ink-caption">{formatMessage(copy.scheduleShownIn, { timezone: String(timezone ?? "") })}</span>}
        </SectionHeading>
        {runs.isPending && <div className="p-5" role="status" aria-label={copy.loadingRuns}><SkeletonTable rows={3} cols={3} /></div>}
        {runs.isError && <div className="p-5"><Button variant="secondary" onClick={() => void runs.refetch()}>{copy.retryLoadingRuns}</Button></div>}
        {runs.data?.items.length === 0 && <EmptyState title={copy.noPublishedRuns} description={copy.openRouteTemplatesAndChoosePublishBesideA} />}
        {runs.data?.items.map(run => <div key={run.id} className="border-b border-line-subtle px-5 py-4 last:border-0">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <p className="font-semibold">{run.plan.name} <Badge tone="neutral">{words(run.state)}</Badge></p>
              <p className="text-sm text-ink-caption">{timestamp.format(new Date(run.scheduled_at))} · {
                vehicleOptions.find(item => item.value === run.vehicle_id)?.label ?? copy.fleetVehicle} · {
                drivers.find(item => item.value === run.driver_id)?.label ?? copy.formerDriver}</p>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              {run.metrics.alerts.map(alert => <Badge key={alert} tone="warning">{alert === "distance" ? copy.distanceOverPlan : copy.energyOverPlan}</Badge>)}
              <Button variant="secondary" onClick={() => setSelectedRun(activeRun?.id === run.id ? null : run.id)}>
                {activeRun?.id === run.id ? copy.closeDetails : copy.viewRun}
              </Button>
            </div>
          </div>
          {activeRun?.id === run.id && <div className="mt-4 space-y-4 border-t border-line pt-4">
            <RunDetails run={run} formatTime={timestamp} decide={(eventId, decision) =>
              mutate(`/route-runs/${run.id}/events/${eventId}/decision`, "POST", { revision: run.revision, decision })} />
            {["published", "started"].includes(run.state) && <div className="flex flex-wrap gap-2">
              <Button variant="secondary" disabled={save.isPending}
                onClick={() => openDialog(() => setReassigning(run))}>
                {run.state === "started" ? copy.handOff : copy.reassign}
              </Button>
              {run.state === "published" && <Button variant="secondary" disabled={save.isPending}
                onClick={() => { if (window.confirm(copy.cancelThisPublishedRoute)) mutate(`/route-runs/${run.id}`, "PATCH", { revision: run.revision, cancel: true }); }}>
                {copy.cancelRun}
              </Button>}
            </div>}
          </div>}
        </div>)}
        {(runPage > 1 || runs.data?.has_more) && pageControls(runPage, setRunPage, runs.data?.has_more)}
      </Card>
      <RouteReport base={base} org={org} />
    </section>
    {editing && <TemplateEditor
      key={editing === "new" ? draftId : editing.id}
      template={editing === "new" ? undefined : editing} busy={save.isPending} failure={failure}
      cancel={closeDialog(() => setEditing(null))}
      onSave={plan => editing === "new"
        ? mutate("/route-templates", "POST", { id: draftId, plan })
        : mutate(`/route-templates/${editing.id}`, "PATCH", { revision: editing.revision, plan })}
    />}
    {publishing && <PublishForm plan={publishing.plan} key={publishing.id} vehicles={vehicleOptions} drivers={drivers} timezone={timezone}
      busy={save.isPending} failure={failure} cancel={closeDialog(() => setPublishing(null))}
      publish={(vehicle, driver, date) => mutate("/route-runs", "POST", {
        id: draftId, template_id: publishing.id, template_revision: publishing.revision,
        vehicle_id: vehicle, driver_id: driver, scheduled_at: date,
      })}
    />}
    {reassigning && <ReassignDialog
      action={reassigning.state === "started" ? copy.handOff : copy.reassign}
      drivers={drivers.filter(driver => driver.value !== reassigning.driver_id)}
      cancel={closeDialog(() => setReassigning(null))} busy={save.isPending} failure={failure}
      assign={driver => mutate(`/route-runs/${reassigning.id}`, "PATCH", { revision: reassigning.revision, driver_id: driver })}
    />}
  </div>;
}

function ReassignDialog({ action, drivers, cancel, busy, failure, assign }: {
  action: string; drivers: { value: string; label: string }[];
  cancel: () => void; busy: boolean; failure: string; assign: (driver: string) => void;
}) {
  const copy = useFleetCopy("routes");
  const common = useFleetCopy("common");
  const [driver, setDriver] = useState("");
  return <FleetModal open title={formatMessage(copy.route, { action: String(action) })} onClose={cancel} footer={
    <div className="flex justify-end gap-3">
      <Button type="button" variant="secondary" onClick={cancel} disabled={busy}>{common.cancel}</Button>
      <Button type="submit" form="assign-route" disabled={!driver || busy}>{action}</Button>
    </div>
  }>
    <form id="assign-route" className="space-y-3" onSubmit={event => {
      event.preventDefault();
      if (driver && !busy) assign(driver);
    }}>
      <Select label={copy.newDriver} placeholder={copy.chooseDriver} value={driver} onChange={setDriver} options={drivers} />
      {failure && <p role="alert" className="text-danger">{failure}</p>}
    </form>
  </FleetModal>;
}

function RouteReport({ base, org }: { base: string; org: string }) {
  const copy = useFleetCopy("routes");
  const metric = (value: number | null, unit: string) => formatMetric(copy.unavailable, value, unit);
  const common = useFleetCopy("common");
  const [open, setOpen] = useState(false);
  const [range, setRange] = useState<{ from: string; through: string } | null>(null);
  const report = useQuery({
    queryKey: ["routes", org, "report", range],
    enabled: range != null,
    queryFn: () => apiGet<{
      currency: string | null; timezone: string; completed_runs: number; alerts: number;
      recorded_runs: number; recorded_distance_km: number; recorded_spend_per_km: number | null;
      estimated_runs: number; estimated_cost_per_km: number | null;
    }>(`${base}/route-runs/report?from=${range?.from}&through=${range?.through}`),
  });
  return <Card className="space-y-3 p-4">
    <div className="flex flex-wrap items-center justify-between gap-3">
      <h2 className="font-display font-semibold">{copy.fleetRouteCostReport}</h2>
      <Button variant="secondary" onClick={() => setOpen(true)}>{copy.compareCompletedRuns}</Button>
    </div>
    <FleetModal open={open} title={copy.compareCompletedRuns} onClose={() => setOpen(false)} footer={
      <div className="flex justify-end gap-3">
        <Button type="button" variant="secondary" onClick={() => setOpen(false)}>{common.cancel}</Button>
        <Button type="submit" form="route-report">{copy.compareRuns}</Button>
      </div>
    }>
      <form id="route-report" className="grid gap-3 sm:grid-cols-2" onSubmit={event => {
        event.preventDefault();
        const data = new FormData(event.currentTarget);
        setRange({ from: String(data.get("from")), through: String(data.get("through")) });
        setOpen(false);
      }}>
        <Input label={copy.from} type="date" name="from" required defaultValue={range?.from} />
        <Input label={copy.through} type="date" name="through" required defaultValue={range?.through} />
      </form>
    </FleetModal>
    {range && <p className="text-sm text-ink-caption">{range.from}{" "}{formatMessage(copy.to, { through: String(range.through ?? "") })}</p>}
    {range && report.isPending && <p role="status">{copy.calculatingRouteCost}</p>}
    {report.error && <p role="alert" className="text-danger">{report.error.message}</p>}
    {report.data && <dl className="grid gap-3 sm:grid-cols-3">
      <div><dt className="text-sm text-ink-caption">{copy.completedRuns}</dt><dd>{report.data.completed_runs}</dd></div>
      <div><dt className="text-sm text-ink-caption">{copy.recordedSpendPerKm}</dt>
        <dd>{metric(report.data.recorded_spend_per_km, `${report.data.currency ?? ""}/km`)}</dd>
        <dd className="text-sm text-ink-caption">{report.data.recorded_runs}{" "}{copy.matchedRuns}</dd></div>
      <div><dt className="text-sm text-ink-caption">{copy.estimatedCostPerKm}</dt>
        <dd>{metric(report.data.estimated_cost_per_km, `${report.data.currency ?? ""}/km`)}</dd>
        <dd className="text-sm text-ink-caption">{report.data.estimated_runs}{" "}{copy.matchedRuns}</dd></div>
    </dl>}
  </Card>;
}

function RunDetails({ run, formatTime, decide }: { run: Run; formatTime: Intl.DateTimeFormat; decide: (id: string, action: string) => void }) {
  const copy = useFleetCopy("routes");
  const metric = (value: number | null, unit: string) => formatMetric(copy.unavailable, value, unit);
  const words = (value: string) => lookupLabel(copy.labels, value) ?? value.replaceAll("_", " ");
  const m = run.metrics;
  const lastStop = new Map(run.events.filter(event => event.status === "accepted" && event.action.kind === "stop")
    .map(event => [event.action.stop_id, event]));
  const currency = m.currency ?? "";
  const fields = [
    [copy.plannedDistance, metric(run.plan.expected_distance_km, "km")],
    [copy.odometerDistance, metric(m.distance_km, "km")],
    [copy.gpsDistance, metric(m.gps_distance_km, "km")],
    [copy.gpsCoverage, m.gps_complete ? copy.gpsCovered : copy.gpsMissing],
    [copy.distanceVariance, metric(m.distance_variance_percent, "%")],
    [copy.recordedSpend, metric(m.recorded_spend, currency)],
    [copy.recordedSpendPerKm, metric(m.recorded_spend_per_km, `${currency}/km`)],
    [copy.estimatedOperatingCost, metric(m.estimated_operating_cost, currency)],
    [copy.estimatedCostPerKm, metric(m.estimated_cost_per_km, `${currency}/km`)],
    [copy.estimatedEnergy, metric(m.estimated_energy, m.energy_unit ?? "")],
    [copy.energyVariance, metric(m.energy_variance_percent, "%")],
  ];
  if (run.plan.expected_duration_min) fields.push([copy.plannedDuration, metric(run.plan.expected_duration_min, "min")]);
  if (run.plan.energy_budget) fields.push([copy.plannedEnergyBudget, metric(run.plan.energy_budget.amount, run.plan.energy_budget.currency)]);
  return <>
    <dl className="grid grid-cols-2 gap-3 md:grid-cols-4">{fields.map(([label, value]) =>
      <div key={label}><dt className="text-sm text-ink-caption">{label}</dt><dd className="font-semibold tabular-nums">{value}</dd></div>)}</dl>
    {m.cross_currency_records > 0 && <p className="text-sm text-ink-caption">{m.cross_currency_records}{" "}{copy.linkedExpensesUseAnotherCurrency}</p>}
    {m.linked_costs.length > 0 && <ul className="space-y-1 text-sm">{m.linked_costs.map(cost =>
      <li key={`${cost.kind}:${cost.source_id}`}>{words(cost.category)}: {metric(cost.amount, cost.currency)}</li>)}</ul>}
    <PathPreview path={run.plan.path} stops={run.plan.stops} />
    <ol className="space-y-2">{run.plan.stops.map((stop, index) => {
      const event = lastStop.get(stop.id);
      return <li key={stop.id} className="flex flex-wrap justify-between gap-2 border-b border-line pb-2">
        <span>{index + 1}. {stop.name}{stop.address && <span className="block text-sm text-ink-caption">{stop.address}</span>}</span>
        <span className="text-sm text-ink-caption">
          {event ? `${event.action.state ? words(event.action.state) : ""} · ${formatTime.format(new Date(event.event_at))}` : copy.pending}
          {event?.action.reason && <span className="block">{event.action.reason}</span>}
        </span>
      </li>;
    })}</ol>
    {run.events.some(event => event.action.kind === "inspection" && event.status === "accepted") &&
      <p className="text-sm text-ink-caption">{copy.preTripInspectionLinked}</p>}
    {run.events.filter(event => event.status === "review").map(event => <div key={event.id} className="flex flex-wrap items-center gap-2">
      <Badge tone="warning">{copy.needsReview}</Badge>
      <span className="text-sm">{words(event.action.kind)} · {formatTime.format(new Date(event.event_at))}</span>
      <Button variant="secondary" onClick={() => decide(event.id, "accept")}>{copy.accept}</Button>
      <Button variant="secondary" onClick={() => decide(event.id, "reject")}>{copy.reject}</Button>
    </div>)}
  </>;
}

function TemplateEditor({ template, busy, failure, cancel, onSave }: {
  template?: Template; busy: boolean; failure: string; cancel: () => void; onSave: (plan: Plan) => void;
}) {
  const copy = useFleetCopy("routes");
  const common = useFleetCopy("common");
  const p = template?.plan;
  const [legs, setLegs] = useState(() => splitPath(p?.path));
  const [stops, setStops] = useState(() => p?.stops ?? [{ id: crypto.randomUUID(), name: "", address: "" }]);
  const parsed = parsePath(stops, legs);
  const pathError = parsed.error ? formatMessage(copy[parsed.error], { stop: parsed.stop, line: parsed.line })
    : p?.path && !parsed.path ? copy.pathRequired : "";
  const [error, setError] = useFleetMessageState("routes", "");
  function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const values = new FormData(event.currentTarget);
    const string = (key: string) => String(values.get(key) ?? "").trim();
    const number = (key: string) => string(key) ? Number(string(key)) : null;
    const budget = number("budget"), quantity = number("quantity"), unit = string("unit");
    if (budget != null && !/^[A-Z]{3}$/.test(string("currency"))) { setError({ key: "enterAThreeLetterBudgetCurrency" }); return; }
    if (quantity != null && unit !== "L" && unit !== "kWh") { setError({ key: "chooseAnEnergyUnit" }); return; }
    if (busy || pathError) return;
    setError("");
    onSave({
      path: parsed.path,
      name: string("name"), stops: stops.map(stop => ({ ...stop, name: stop.name.trim(), address: stop.address?.trim() || null })),
      expected_distance_km: Number(string("distance")), expected_duration_min: number("duration"),
      energy_budget: budget == null ? null : { amount: budget, currency: string("currency") },
      expected_energy: quantity == null ? null : { quantity, unit: unit === "L" ? "L" : "kWh" },
      distance_alert_percent: number("distanceAlert"), energy_alert_percent: number("energyAlert"),
    });
  }
  function change(id: string, property: "name" | "address", value: string) {
    setStops(current => current.map(stop => stop.id === id ? { ...stop, [property]: value } : stop));
  }
  return <FleetModal open title={template ? copy.editTemplate : copy.newTemplate} onClose={cancel} wide footer={
    <div className="flex justify-end gap-3">
      <Button type="button" variant="secondary" onClick={cancel} disabled={busy}>{common.cancel}</Button>
      <Button type="submit" form="route-template" disabled={busy || !!pathError}>{copy.saveTemplate}</Button>
    </div>
  }>
    <form id="route-template" onSubmit={save} className="space-y-4">
      <div className="grid gap-3 sm:grid-cols-3">
        <Input label={copy.templateName} name="name" required maxLength={160} defaultValue={p?.name} />
        <Input label={copy.expectedDistanceInKm} name="distance" type="number" step="any" min="0.01" required defaultValue={p?.expected_distance_km} />
        <Input label={copy.expectedMinutes} name="duration" type="number" min="1" defaultValue={p?.expected_duration_min ?? ""} />
      </div>
      <div className="space-y-2">
        <p className="font-medium">{copy.stopsInPlannedOrder}</p>
        <p className="text-sm text-ink-caption">{copy.coordinateHelp}</p>
        {stops.map((stop, index) => <div key={stop.id} className="space-y-2 rounded-lg border border-line p-3">
          <div className="grid items-end gap-2 sm:grid-cols-[1fr_1fr_auto_auto]">
          <Input label={formatMessage(copy.stop, { value: String(index + 1) })} required maxLength={160} value={stop.name} onChange={event => change(stop.id, "name", event.target.value)} />
          <Input label={copy.address} maxLength={300} value={stop.address ?? ""} onChange={event => change(stop.id, "address", event.target.value)} />
          <Button type="button" variant="secondary" disabled={index === 0} onClick={() => setStops(current => {
            const next = [...current]; [next[index - 1], next[index]] = [next[index], next[index - 1]]; return next;
          })}>{copy.moveUp}</Button>
          <Button type="button" variant="secondary" disabled={stops.length === 1} onClick={() => setStops(current => current.filter(item => item.id !== stop.id))}>{copy.remove}</Button>
          </div>
          <label className="flex flex-col gap-1 text-xs text-ink-caption">
            {copy.coordinates}{index === stops.length - 1 ? " · " + copy.destination : ""}
            <textarea className="rounded-md border border-line-strong bg-field p-2 font-mono text-sm text-ink"
              rows={3} spellCheck={false} placeholder={"16.805, 96.155\n16.811, 96.161"}
              value={legs[stop.id] ?? ""} onChange={e => setLegs({ ...legs, [stop.id]: e.target.value })} />
          </label>
        </div>)}
        <Button type="button" variant="secondary" disabled={stops.length >= 100}
          onClick={() => setStops(current => [...current, { id: crypto.randomUUID(), name: "", address: "" }])}>{copy.addStop}</Button>
      </div>
      {pathError ? <p role="alert" className="text-sm text-danger">{pathError}</p>
        : parsed.path ? <PathPreview path={parsed.path} stops={stops} />
        : <p className="text-sm text-ink-caption">{copy.draftPath}</p>}
      <div className="grid gap-3 sm:grid-cols-3">
        <Input label={copy.energyBudget} name="budget" type="number" min="0" step="any" defaultValue={p?.energy_budget?.amount} />
        <Input label={copy.budgetCurrency} name="currency" maxLength={3} defaultValue={p?.energy_budget?.currency} />
        <Input label={copy.expectedEnergy} name="quantity" type="number" min="0.01" step="any" defaultValue={p?.expected_energy?.quantity} />
        <label className="flex flex-col gap-1.5 text-xs text-ink-caption">{copy.energyUnit}
          <select name="unit" defaultValue={p?.expected_energy?.unit ?? ""} className="h-11 rounded-md border border-line-strong bg-field px-3 text-ink">
            <option value="">{copy.chooseUnit}</option><option value="L">{copy.litres}</option><option value="kWh">{copy.kwh}</option>
          </select>
        </label>
        <Input label={copy.distanceAlertAbovePlan} name="distanceAlert" type="number" min="0" max="1000" step="any" defaultValue={p?.distance_alert_percent ?? 15} />
        <Input label={copy.energyAlertAbovePlan} name="energyAlert" type="number" min="0" max="1000" step="any" defaultValue={p?.energy_alert_percent ?? 20} />
      </div>
      {(error || failure) && <p role="alert" className="text-danger">{error || failure}</p>}
    </form>
  </FleetModal>;
}

function toInstant(value: string, timeZone: string) {
  const expected = Date.parse(`${value}:00Z`);
  const local = new Intl.DateTimeFormat("sv-SE", { timeZone, year: "numeric", month: "2-digit", day: "2-digit",
    hour: "2-digit", minute: "2-digit", hourCycle: "h23" });
  let instant = expected;
  for (let attempt = 0; attempt < 3; attempt++) {
    const wall = local.format(new Date(instant)).replace(" ", "T");
    if (wall === value) return new Date(instant).toISOString();
    instant += expected - Date.parse(`${wall}:00Z`);
  }
  return null;
}

function PublishForm({ plan, vehicles, drivers, timezone, busy, failure, cancel, publish }: {
  plan: Plan; vehicles: { value: string; label: string }[]; drivers: { value: string; label: string }[];
  timezone: string; busy: boolean; failure: string; cancel: () => void; publish: (vehicle: string, driver: string, date: string) => void;
}) {
  const copy = useFleetCopy("routes");
  const common = useFleetCopy("common");
  const [vehicle, setVehicle] = useState("");
  const [driver, setDriver] = useState("");
  const [error, setError] = useFleetMessageState("routes", "");
  return <FleetModal open title={copy.publishRoute} onClose={cancel} footer={
    <div className="flex justify-end gap-3">
      <Button type="button" variant="secondary" onClick={cancel} disabled={busy}>{common.cancel}</Button>
      <Button type="submit" form="publish-route" disabled={busy || !vehicle || !driver}>{copy.publishRoute}</Button>
    </div>
  }>
    <form id="publish-route" className="space-y-3" onSubmit={event => {
      event.preventDefault();
      const date = new FormData(event.currentTarget).get("schedule");
      if (typeof date !== "string" || !date || !vehicle || !driver || busy) return;
      setError("");
      try {
        const instant = toInstant(date, timezone);
        if (!instant) { setError({ key: "chooseAnExistingLocalTimeInTheReporting" }); return; }
        publish(vehicle, driver, instant);
      }
      catch (error) { setError(error instanceof Error ? error.message : { key: "checkTheSchedule" }); }
    }}>
      <PathPreview path={plan.path} stops={plan.stops} />
      <div className="grid gap-3">
        <Select label={copy.vehicle} value={vehicle} onChange={setVehicle} options={vehicles} placeholder={copy.chooseVehicle} />
        <Select label={copy.assignedDriver} value={driver} onChange={setDriver} options={drivers} placeholder={copy.chooseDriver} />
        <Input label={formatMessage(copy.startIn, { timezone: String(timezone) })} name="schedule" type="datetime-local" required />
      </div>
      {(error || failure) && <p role="alert" className="text-danger">{error || failure}</p>}
    </form>
  </FleetModal>;
}
