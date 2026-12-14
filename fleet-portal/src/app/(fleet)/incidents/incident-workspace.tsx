"use client";

import { useFleetCopy } from "@/i18n/context";
import { formatMessage, lookupLabel } from "@/i18n/format";
import { inboxHref } from "@/lib/work-order-inbox";
import { useState, type FormEvent } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import Link from "next/link";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Badge } from "@dco/ui/components/badge";
import { Table, TableBody, TableCell, TableHead, TableHeadCell, TableRow } from "@dco/ui/components/table";
import { ServiceDialog } from "@/components/maintenance/service-dialog";
import { Card } from "@dco/ui/components/card";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Select } from "@dco/ui/components/select";
import { apiDownload, apiGet, apiPatch, apiPost, apiPut, apiRequest } from "@/lib/api/client";
import { parseApiError } from "@/lib/api/errors";
import type { components, paths } from "@/lib/api/schema";
import { useVehicles, useMembers } from "@/lib/api/hooks";
import { workOrderHref } from "@/lib/fleet-record-links";

const categories = ["accident", "breakdown", "damage", "other"];
const message = (error: unknown, fallback: string) => error instanceof Error ? error.message : fallback;
type Incident = components["schemas"]["FleetIncident"];
type Detail = paths["/organizations/{id}/incidents/{incidentId}"]["get"]["responses"][200]["content"]["application/json"];
type Repair = Detail["repairs"][number];
const localInput = (date: Date) => new Date(date.getTime() - date.getTimezoneOffset() * 60_000).toISOString().slice(0, 16);

export function Incidents({ org, manage, embedded = false }: { org: string; manage: boolean; embedded?: boolean }) {
  const labels = useFleetCopy("workOrders");
  const copy = useFleetCopy("incidents");
  const readable = (value: string) => lookupLabel(copy.eventLabels, value) ?? value.replaceAll("_", " ");
  const base = `/organizations/${org}/incidents`;
  const [page, setPage] = useState(1);
  const router = useRouter();
  const params = useSearchParams();
  const selected = params.get("incident") ?? "";
  const setSelected = (id: string) => router.replace(embedded ? inboxHref(params, { incident: id }) : id ? `/incidents?incident=${encodeURIComponent(id)}` : "/incidents", { scroll: false });
  const [editing, setEditing] = useState<"new" | "edit" | null>(null);
  const cache = useQueryClient();
  const refresh = async () => {
    await Promise.all([
      cache.invalidateQueries({ queryKey: [base] }),
      cache.invalidateQueries({ queryKey: ["fleet", "work-order-inbox", org] }),
      cache.invalidateQueries({ queryKey: ["fleet", "vehicle-history", org] }),
      cache.invalidateQueries({ queryKey: ["fleet", "work-orders", org] }),
    ]);
  };
  const list = useQuery({ enabled: !embedded, queryKey: [base, "list", page], queryFn: () => apiGet<{ items: Incident[]; hasMore: boolean }>(`${base}?page=${page}`) });
  const detail = useQuery({
    queryKey: [base, selected],
    queryFn: () => apiGet<Detail>(`${base}/${encodeURIComponent(selected)}`),
    enabled: !!selected,
  });
  const vehicles = useVehicles(org);
  const members = useMembers(org, manage);
  const vehicleName = (id: string) => vehicles.data?.items.find(v => v.id === id)?.name ?? id;
  const person = (id: string | null) => {
    const member = members.data?.items.find(m => m.user_id === id);
    return member?.display_name || member?.email || id || copy.unconfirmed;
  };
  const incident = detail.data;

  return <div className="flex flex-col gap-6">
    {embedded ? (manage && <Button onClick={() => setEditing("new")}>{copy.reportIncident}</Button>) : <>
    <FleetGuideHeader guide="incidents" title={copy.incidents} description={copy.reviewVehicleIncidentsAndTheWorkOrdersThey}
      actions={manage ? <Button onClick={() => setEditing("new")}>{copy.reportIncident}</Button> : undefined} />
    <Card>
      <SectionHeading title={copy.incidentReports} count={page === 1 && list.data && !list.data.hasMore ? list.data.items.length : undefined} />
      {list.isPending ? (
        <div className="p-5" role="status" aria-label={copy.loadingIncidents}><SkeletonTable rows={3} cols={5} /></div>
      ) : list.isError ? (
        <div className="flex items-center gap-3 p-5" role="alert">
          <p className="text-sm text-danger">{message(list.error, copy.requestFailed)}</p>
          <Button size="sm" variant="secondary" onClick={() => void list.refetch()}>{copy.retry}</Button>
        </div>
      ) : list.data.items.length === 0 ? (
        <EmptyState
          title={page === 1 ? copy.noIncidentsReported : copy.noIncidentsOnThisPage}
          description={page > 1 ? copy.goToThePreviousPageToSeeEarlier : manage
            ? copy.reportAVehicleAccidentBreakdownOrDamage
            : copy.reportedIncidentsAndTheirLinkedWorkOrdersWill}
        />
      ) : <Table aria-label={copy.incidents}>
        <TableHead><TableRow>
          <TableHeadCell>{copy.vehicle}</TableHeadCell>
          <TableHeadCell>{copy.incident}</TableHeadCell>
          <TableHeadCell>{copy.eventTime}</TableHeadCell>
          <TableHeadCell>{copy.status}</TableHeadCell>
          <TableHeadCell className="text-right">{copy.action}</TableHeadCell>
        </TableRow></TableHead>
        <TableBody>{list.data.items.map(item => <TableRow key={item.id}>
          <TableCell className="font-medium">{vehicleName(item.vehicleId)}</TableCell>
          <TableCell className="min-w-44">
            <span className="font-medium capitalize">{readable(item.category)}</span>
            <p className="line-clamp-2 max-w-md break-words text-xs text-ink-caption">{item.description}</p>
          </TableCell>
          <TableCell className="whitespace-nowrap"><time dateTime={item.eventAt}>{new Date(item.eventAt).toLocaleString()}</time></TableCell>
          <TableCell><Badge tone={item.closedAt ? "neutral" : "warning"}>{item.closedAt ? copy.closed : copy.open}</Badge></TableCell>
          <TableCell className="text-right"><Button size="sm" variant="secondary" onClick={() => setSelected(item.id)}
            aria-label={formatMessage(copy.viewForOn, { readable: String(readable(item.category)), vehicleName: String(vehicleName(item.vehicleId)), value3: String(new Date(item.eventAt).toLocaleString()) })}>{copy.view}</Button></TableCell>
        </TableRow>)}</TableBody>
      </Table>}
    </Card>
    {(page > 1 || list.data?.hasMore) && <div className="flex gap-2">
      <Button variant="secondary" disabled={page === 1} onClick={() => setPage(page - 1)}>{copy.previous}</Button>
      <Button variant="secondary" disabled={!list.data?.hasMore} onClick={() => setPage(page + 1)}>{copy.next}</Button>
    </div>}
    </>}
    {editing && <IncidentForm key={editing === "new" ? "new" : selected} base={base} org={org}
      incident={editing === "edit" ? incident : undefined}
      onCancel={() => setEditing(null)} onSave={async id => {
        setSelected(id); setPage(1); setEditing(null); await refresh();
      }} />}
    {selected && !editing && <ServiceDialog title={incident ? vehicleName(incident.vehicleId) : copy.incidentDetails} onClose={() => setSelected("")}>
      {detail.isPending && <p role="status">{copy.loadingIncident}</p>}
      {detail.isError && <p role="alert">{message(detail.error, copy.requestFailed)} <Button onClick={() => void detail.refetch()}>{copy.retry}</Button></p>}
      {incident && <div className="flex flex-col gap-4">
        <p className="flex flex-wrap items-center gap-2">
          <span className="capitalize">{readable(incident.category)} · {labels.severity} {readable(incident.severity)}</span>
          <time dateTime={incident.eventAt}>{new Date(incident.eventAt).toLocaleString()}</time>
          <Badge tone={incident.closedAt ? "neutral" : "warning"}>{incident.closedAt ? copy.closed : copy.open}</Badge>
        </p>
        <p className="whitespace-pre-wrap">{incident.description}</p>
        {manage && <p>{formatMessage(copy.driverAtEvent, { person: String(person(incident.driverAtEventId) ?? "") })}</p>}
        {incident.closedAt && <p>{formatMessage(copy.reviewed, { value: String(new Date(incident.closedAt).toLocaleString() ?? "") })}{manage && incident.closedBy ? formatMessage(copy.by, { person: String(person(incident.closedBy)) }) : ""}{incident.reviewNote ? ` · ${incident.reviewNote}` : ""}</p>}
        <div className="flex flex-wrap gap-2">{incident.photoIds.map((id, index) => <IncidentPhoto key={id} path={`${base}/${incident.id}/photos/${id}`} number={index + 1} />)}</div>
        <h3 className="font-semibold">{copy.linkedWorkOrders}</h3>
        {incident.repairs.length === 0 ? <p>{copy.noLinkedWorkOrders}</p> : <ul className="list-disc pl-5">
          {incident.repairs.map(repair => <li key={repair.id}><Link className="underline" href={workOrderHref(incident.vehicleId, repair.id)}>{repair.description}</Link> · {readable(repair.status)}</li>)}
        </ul>}
        {manage && incident.originalReport && <details>
          <summary>{labels.original}</summary>
          <p>{readable(incident.originalReport.category)} · {readable(incident.originalReport.severity)} · {new Date(incident.originalReport.eventAt).toLocaleString()} · {person(incident.originalReport.driverAtEventId)}</p>
          <p className="whitespace-pre-wrap">{incident.originalReport.description}</p>
        </details>}
        {manage && !!incident.history?.length && <details>
          <summary>{labels.changes}</summary>
          {incident.history.map((event, index) => <p key={index} className="mt-2 text-sm">
            {new Date(event.at).toLocaleString()} · {person(event.actorId)} · {lookupLabel(copy.actions, event.action) ?? event.action} {event.note}
          </p>)}
        </details>}
        {manage && <p className="text-sm text-ink-caption">{labels.independent}</p>}
        {manage && <IncidentActions key={incident.id} org={org} path={`${base}/${incident.id}`} incident={incident}
          refresh={refresh} edit={() => setEditing("edit")} />}
      </div>}
    </ServiceDialog>}
  </div>;
}

function IncidentPhoto({ path, number }: { path: string; number: number }) {
  const copy = useFleetCopy("incidents");
  const download = useMutation({ mutationFn: async () => {
    const blob = await apiDownload(path);
    const url = URL.createObjectURL(blob);
    const anchor = document.createElement("a");
    anchor.href = url;
    anchor.download = `incident-photo-${number}.${blob.type === "image/png" ? "png" : blob.type === "image/heic" ? "heic" : "jpg"}`;
    anchor.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  } });
  return <div><Button variant="secondary" disabled={download.isPending} onClick={() => download.mutate()}>{formatMessage(copy.downloadPhoto, { number: String(number ?? "") })}</Button>
    {download.isError && <p role="alert">{message(download.error, copy.requestFailed)}</p>}</div>;
}

function IncidentForm({ base, org, incident, onSave, onCancel }: {
  base: string; org: string; incident?: Incident; onSave: (id: string) => Promise<void>; onCancel: () => void;
}) {
  const copy = useFleetCopy("incidents");
  const readable = (value: string) => lookupLabel(copy.eventLabels, value) ?? value.replaceAll("_", " ");
  const options = (values: string[]) => values.map(value => ({ value, label: readable(value) }));
  const common = useFleetCopy("common");
  const vehicles = useVehicles(org);
  const members = useMembers(org);
  const [vehicle, setVehicle] = useState(incident?.vehicleId ?? "");
  const [time, setTime] = useState(() => localInput(incident ? new Date(incident.eventAt) : new Date()));
  const labels = useFleetCopy("workOrders");
  const [severity, setSeverity] = useState<string>(incident?.severity ?? "medium");
  const [revision] = useState(incident?.updatedAt);
  const [category, setCategory] = useState(incident?.category ?? categories[0]);
  const [description, setDescription] = useState(incident?.description ?? "");
  const [driver, setDriver] = useState(incident?.driverAtEventId ?? "");
  const [photos, setPhotos] = useState<{ file: File; id: string }[]>([]);
  const [id] = useState(() => crypto.randomUUID());
  const validTime = Boolean(time && Number.isFinite(Date.parse(time)));
  const suggestions = useQuery({
    queryKey: [base, "driver-suggestions", vehicle, time],
    queryFn: () => apiGet<{ id: string; name: string | null }[]>(`${base}/driver-suggestions?${new URLSearchParams({ vehicle_id: vehicle, event_at: new Date(time).toISOString() })}`),
    enabled: !!vehicle && validTime,
  });
  const save = useMutation({
    mutationFn: async () => {
      const fields = { severity, expected_updated_at: revision, category, description, event_at: incident && time === localInput(new Date(incident.eventAt)) ? undefined : new Date(time).toISOString(), driver_at_event_id: driver || (incident ? null : undefined) };
      if (incident) return apiPatch<Incident>(`${base}/${incident.id}`, fields);
      for (const photo of photos) {
        const form = new FormData();
        form.append("id", photo.id);
        form.append("purpose", "incident_photo");
        form.append("vehicle_id", vehicle);
        form.append("file", photo.file);
        const response = await apiRequest("/media", { method: "POST", body: form });
        if (!response.ok) throw await parseApiError(response);
      }
      return apiPost<Incident>(base, { ...fields, id, vehicle_id: vehicle, photo_ids: photos.map(photo => photo.id) });
    },
    onSuccess: data => onSave(data.id),
  });
  function submit(e: FormEvent<HTMLFormElement>) { e.preventDefault(); save.mutate(); }
  const suggested = suggestions.data ?? [];
  const knownDrivers = members.data?.items.filter(member => member.role === "org_driver") ?? [];
  const driverOptions = [...new Set([...suggested.map(item => item.id), ...knownDrivers.map(item => item.user_id), ...(driver ? [driver] : [])])]
    .map(value => {
      const suggestion = suggested.find(item => item.id === value);
      const member = knownDrivers.find(item => item.user_id === value);
      return { value, label: `${suggestion?.name || member?.display_name || member?.email || value}${suggestion ? copy.assignedAtEvent : ""}` };
    });
  return <ServiceDialog title={incident ? copy.editIncident : copy.reportIncident} onClose={onCancel} busy={save.isPending}><form onSubmit={submit} className="flex flex-col gap-3">
    {!incident && <Select label={copy.vehicle} value={vehicle} onChange={value => { setVehicle(value); setDriver(""); setPhotos([]); }}
      placeholder={copy.chooseAVehicle} options={vehicles.data?.items.map(v => ({ value: v.id, label: `${v.name} · ${v.license_plate}` })) ?? []} />}
    {!incident && vehicles.isError && <p role="alert">{message(vehicles.error, copy.requestFailed)}</p>}
    <Select label={labels.severity} value={severity} onChange={setSeverity} options={options(["low","medium","high","critical"])} />
    <Select label={copy.category} value={category} onChange={setCategory} options={options(categories)} />
    <Input label={copy.eventTimeLocal} type="datetime-local" required value={time} onChange={e => setTime(e.target.value)} />
    <label className="flex flex-col gap-1">{copy.description}<textarea className="rounded border border-line-strong bg-field p-2" required maxLength={2000} value={description} onChange={e => setDescription(e.target.value)} /></label>
    <Select label={copy.driverAtEvent2} value={driver} onChange={setDriver} placeholder={copy.unconfirmed} options={driverOptions} />
    {suggestions.isError && <p role="alert">{message(suggestions.error, copy.requestFailed)}</p>}
    {!incident && <Input key={vehicle} type="file" label={copy.photosUpToFive} accept="image/jpeg,image/png,image/heic" multiple
      onChange={e => setPhotos(Array.from(e.target.files ?? []).map(file => ({ file, id: crypto.randomUUID() })))} />}
    {photos.length > 5 && <p role="alert">{copy.chooseAtMostFivePhotos}</p>}
    {save.isError && <p role="alert">{message(save.error, copy.requestFailed)}</p>}
    <div className="flex gap-2"><Button type="submit" disabled={save.isPending || !vehicle || !validTime || !description.trim() || photos.length > 5}>
      {save.isPending ? copy.saving : copy.saveIncident}
    </Button><Button type="button" variant="secondary" disabled={save.isPending} onClick={onCancel}>{common.cancel}</Button></div>
  </form></ServiceDialog>;
}

function IncidentActions({ org, path, incident, refresh, edit }: {
  org: string; path: string; incident: Detail; refresh: () => Promise<void>; edit: () => void;
}) {
  const copy = useFleetCopy("incidents");
  const readable = (value: string) => lookupLabel(copy.eventLabels, value) ?? value.replaceAll("_", " ");
  const options = (values: string[]) => values.map(value => ({ value, label: readable(value) }));
  const [note, setNote] = useState("");
  const [repairId, setRepairId] = useState("");
  const [createRepair, setCreateRepair] = useState(false);
  const [newRepairId, setNewRepairId] = useState(() => crypto.randomUUID());
  const [description, setDescription] = useState("");
  const [odometer, setOdometer] = useState("");
  const [issue, setIssue] = useState("other");
  const [urgency, setUrgency] = useState("medium");
  const orders = useQuery({ queryKey: [path, "available-work-orders"],
    queryFn: () => apiGet<{ items: (Repair & { vehicle_id: string })[] }>(`/organizations/${org}/work-orders?vehicle_id=${incident.vehicleId}`), enabled: !incident.closedAt });
  const action = useMutation({
    mutationFn: async (type: "close" | "reopen" | "link" | "create") => {
      if (type === "link") return apiPut(`${path}/work-orders/${repairId}`, {});
      if (type === "create") return apiPost(`${path}/work-orders`, {
        id: newRepairId, description, odometer_km: Number(odometer), issue_type: issue, urgency,
      });
      return apiPost(`${path}/${type}`, { expected_updated_at: incident.updatedAt, review_note: type === "close" ? note : undefined });
    },
    onSuccess: async (_, type) => {
      if (type === "link") setRepairId("");
      if (type === "create") { setCreateRepair(false); setNewRepairId(crypto.randomUUID()); setDescription(""); setOdometer(""); }
      if (type === "close") setNote("");
      await refresh();
    },
  });
  return <div className="flex flex-col gap-3">
    {action.isError && <p role="alert">{message(action.error, copy.requestFailed)}</p>}
    {incident.closedAt ? <Button disabled={action.isPending} onClick={() => action.mutate("reopen")}>{copy.reopenIncident}</Button> : <>
      <Button variant="secondary" onClick={edit}>{copy.editIncident}</Button>
      <div className="flex flex-wrap items-end gap-2">
        <Select label={copy.existingWorkOrder} placeholder={copy.chooseAWorkOrder} value={repairId} onChange={setRepairId}
          options={orders.data?.items.filter(order => order.vehicle_id === incident.vehicleId && !incident.repairs.some(linked => linked.id === order.id))
            .map(order => ({ value: order.id, label: order.description })) ?? []} />
        <Button variant="secondary" disabled={action.isPending || !repairId} onClick={() => action.mutate("link")}>{copy.linkWorkOrder}</Button>
        <Button variant="secondary" onClick={() => setCreateRepair(value => !value)}>{createRepair ? copy.cancelNewWorkOrder : copy.createWorkOrder}</Button>
      </div>
      {orders.isError && <p role="alert">{message(orders.error, copy.requestFailed)}</p>}
      {createRepair && <form className="flex flex-col gap-2" onSubmit={e => { e.preventDefault(); action.mutate("create"); }}>
        <Input label={copy.repairDescription} value={description} onChange={e => setDescription(e.target.value)} required minLength={10} maxLength={2000} />
        <Input label={copy.odometerKm} type="number" required min={0} step={1} value={odometer} onChange={e => setOdometer(e.target.value)} />
        <Select label={copy.issueType} options={options(["breakdown", "accident", "wear_tear", "scheduled_service", "other"])} value={issue} onChange={setIssue} />
        <Select label={copy.urgency} options={options(["low", "medium", "high", "critical"])} value={urgency} onChange={setUrgency} />
        <Button type="submit" disabled={action.isPending}>{copy.saveWorkOrder}</Button>
      </form>}
      <Input label={copy.reviewNoteOptional} value={note} onChange={e => setNote(e.target.value)} maxLength={2000} />
      <Button disabled={action.isPending} onClick={() => action.mutate("close")}>{copy.closeIncident}</Button>
    </>}
  </div>;
}
