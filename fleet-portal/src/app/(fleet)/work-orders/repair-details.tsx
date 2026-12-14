"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { formatDateTime } from "@dco/ui/lib/format";
import { FleetModal } from "@/components/layout/fleet-modal";
import { useFleetCopy } from "@/i18n/context";
import { lookupLabel } from "@/i18n/format";
import { apiGet } from "@/lib/api/client";
import { useUpdateWorkOrder } from "@/lib/api/hooks";
import type { WorkOrder } from "@/lib/api/types";
import type { paths } from "@/lib/api/schema";

type History = paths["/organizations/{id}/work-orders/{workOrderId}/history"]["get"]["responses"][200]["content"]["application/json"];
type Option = { value: string; label: string };

function owner(order: WorkOrder) {
  return order.assigned_to ?? "";
}

export function RepairDetails({ org, order, options, person }: {
  org: string; order: WorkOrder; options: Option[]; person: (id: string) => string;
}) {
  const copy = useFleetCopy("workOrders");
  const labels = useFleetCopy("incidents");
  const [showHistory, setShowHistory] = useState(false);
  const [editing, setEditing] = useState<WorkOrder | null>(null);
  const history = useQuery({
    queryKey: ["fleet", "repair-history", org, order.id],
    queryFn: () => apiGet<History>(`/organizations/${org}/work-orders/${order.id}/history`),
    enabled: showHistory,
  });
  const name = (item: WorkOrder) => item.assigned_to ? person(item.assigned_to) : copy.unassigned;
  const readable = (key: string) => lookupLabel(labels.eventLabels, key) ?? key;
  const snapshot = (item: WorkOrder) => <p className="break-words text-ink-caption">
    {readable(item.issue_type)} · {readable(item.urgency)} · {readable(item.status)} · {name(item)} · {item.description}
    {item.resolution_notes && " · " + item.resolution_notes}
    {item.cancellation_reason && " · " + item.cancellation_reason}
  </p>;
  return <>
    <p className="text-sm">{copy.assigned} · {name(order)}</p>
    <div className="flex flex-wrap gap-2">
      {["reported", "in_progress"].includes(order.status) &&
        <Button variant="secondary" size="sm" onClick={() => setEditing(order)}>{copy.manage}</Button>}
      <Button variant="secondary" size="sm" aria-expanded={showHistory} onClick={() => setShowHistory(!showHistory)}>{copy.changes}</Button>
    </div>
    {editing && <RepairEditor order={editing} org={org} options={options} close={() => setEditing(null)} />}
    {showHistory && <div className="space-y-2 text-sm">
      {history.isError && <Button onClick={() => void history.refetch()}>{labels.retry}</Button>}
      {history.isLoading && <p role="status">…</p>}
      {history.data && <>
        <p>{copy.original} · {person(order.reported_by)} · {formatDateTime(order.event_at ?? order.reported_at ?? "")}</p>
        {snapshot(history.data.items[0]?.before ?? order)}
        {history.data.items.map((event, index) => <div key={index}>
          <p>{formatDateTime(event.at)} · {person(event.actorId)}</p>
          {snapshot(event.after)}
        </div>)}
      </>}
    </div>}
  </>;
}

function RepairEditor({ order, org, close, options }: {
  order: WorkOrder; org: string; close: () => void; options: Option[];
}) {
  const copy = useFleetCopy("workOrders");
  const labels = useFleetCopy("incidents");
  const [description, setDescription] = useState(order.description);
  const [issue, setIssue] = useState(order.issue_type);
  const [urgency, setUrgency] = useState(order.urgency);
  const [assignee, setAssignee] = useState(owner(order));
  const choicesForOwner = order.assigned_to && !options.some(o => o.value === order.assigned_to)
    ? [...options, { value: order.assigned_to, label: order.assigned_to, disabled: true }] : options;
  const update = useUpdateWorkOrder(org);
  const choices = (values: Record<string,string>) => Object.entries(values).map(([value, label]) => ({ value, label }));
  function save() {
    if (description === order.description && issue === order.issue_type && urgency === order.urgency && assignee === owner(order)) return close();
    update.mutate({
      id: order.id, expected_updated_at: order.updated_at ?? undefined,
      ...(description !== order.description && { description }),
      ...(issue !== order.issue_type && { issue_type: issue }),
      ...(urgency !== order.urgency && { urgency }),
      ...(assignee === owner(order) ? {} : { assigned_to: assignee || null }),
    }, { onSuccess: close });
  }
  return <FleetModal open title={copy.manage} onClose={close} onSubmit={save} loading={update.isPending} confirmLabel={labels.saveWorkOrder}>
    <div className="flex flex-col gap-4">
      <Select label={copy.assignTo} options={choicesForOwner} value={assignee} onChange={setAssignee} />
      <Select label={labels.issueType} options={choices(copy.issueLabels)} value={issue} onChange={setIssue} />
      <Select label={labels.urgency} options={choices(copy.urgencyLabels)} value={urgency} onChange={setUrgency} />
      <Input label={labels.repairDescription} required minLength={10} maxLength={2000} value={description} onChange={e => setDescription(e.target.value)} />
      {update.isError && <p role="alert">{update.error.message}</p>}
    </div>
  </FleetModal>;
}
