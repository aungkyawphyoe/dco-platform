"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage, lookupLabel } from "@/i18n/format";
import { useEffect, useState } from "react";
import Link from "next/link";
import { Table, TableHead, TableHeadCell, TableBody, TableRow, TableCell } from "@dco/ui/components/table";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { FleetModal } from "@/components/layout/fleet-modal";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Skeleton } from "@dco/ui/components/skeleton";
import { InstrumentBand } from "@dco/ui/components/instrument-band";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { Stat } from "@dco/ui/components/stat";
import {
  useCreateInspectionTemplate,
  useUpdateInspectionTemplate,
  useInspectionTemplates,
  useInspections,
} from "@/lib/api/hooks";
import { inspectionStatusTone, type InspectionTemplate } from "@/lib/api/types";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import { formatDateTime } from "@dco/ui/lib/format";

export default function InspectionsPage() {
  const copy = useFleetCopy("inspections");
  const orgId = useOrgId();
  const role = useOrgRole();
  const canManage = role === "org_admin" || role === "org_manager";
  const tabs = [
    { id: "checklists", label: copy.checklistTemplates },
    { id: "history", label: copy.inspectionHistory },
  ] as const;
  const [tab, setTab] = useState<(typeof tabs)[number]["id"]>("checklists");
  const templates = useInspectionTemplates(orgId);
  const { data: inspections, isLoading: inspectionsLoading, error: inspectionsError, refetch: refetchInspections } = useInspections(orgId);
  const createTemplate = useCreateInspectionTemplate(orgId);
  const updateTemplate = useUpdateInspectionTemplate(orgId);
  const [editor, setEditor] = useState<{ id?: string; name: string; items: InspectionTemplate["items"] } | null>(null);
  const [error, setError] = useFleetMessageState("inspections", null);

  useEffect(() => {
    function showLinkedRun() {
      if (window.location.hash.startsWith("#inspection-")) setTab("history");
    }
    showLinkedRun();
    window.addEventListener("hashchange", showLinkedRun);
    return () => window.removeEventListener("hashchange", showLinkedRun);
  }, []);

  useEffect(() => {
    if (tab === "history" && window.location.hash) {
      document.getElementById(window.location.hash.slice(1))?.scrollIntoView({ block: "center" });
    }
  }, [inspections, tab]);

  const runs = inspections?.items ?? [];
  const completed = runs.filter((r) => r.status === "completed").length;
  const inProgress = runs.filter((r) => r.status === "in_progress").length;
  const failedRuns = runs.filter((r) => r.items.some((item) => item.result === "not_ok")).length;

  function edit(template?: InspectionTemplate) {
    setError(null);
    updateTemplate.reset();
    setEditor({
      id: template?.id,
      name: template?.name ?? "",
      items: template?.items ?? [{ item_name: "", required: true }],
    });
  }

  async function save() {
    if (!editor) return;
    const name = editor.name.trim();
    const items = editor.items.map(item => ({ ...item, item_name: item.item_name.trim() }));
    if (!name || items.some(item => !item.item_name) || new Set(items.map(item => item.item_name.toLowerCase())).size !== items.length) {
      setError({ key: "invalidChecklist" });
      return;
    }
    try {
      if (editor.id) await updateTemplate.mutateAsync({ id: editor.id, name, items });
      else await createTemplate.mutateAsync({ name, items });
      setEditor(null);
    } catch {
      setError({ key: "saveError" });
    }
  }

  function moveItem(index: number, offset: -1 | 1) {
    if (!editor) return;
    const items = [...editor.items];
    const target = index + offset;
    [items[index], items[target]] = [items[target], items[index]];
    setEditor({ ...editor, items });
  }

  function changeItem(index: number, changes: Partial<InspectionTemplate["items"][number]>) {
    if (!editor) return;
    setEditor({ ...editor, items: editor.items.map((item, i) => i === index ? { ...item, ...changes } : item) });
  }

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="inspections"
        title={copy.inspections}
        meta={
          runs.length ? formatMessage(copy.runsLoggedWithFailures, { length: String(runs.length), failedRuns: String(failedRuns) }) : undefined
        }
        actions={
          canManage && tab === "checklists" ? <Button onClick={() => edit()}>{copy.newTemplate}</Button> : null
        }
      />

      <div role="tablist" aria-label={copy.inspections} className="flex gap-6 border-b border-line">
        {tabs.map(({ id, label }, index) => (
          <button key={id} type="button" role="tab" id={`inspections-${id}-tab`}
            aria-controls={`inspections-${id}-panel`} aria-selected={tab === id} tabIndex={tab === id ? 0 : -1}
            onClick={() => setTab(id)}
            onKeyDown={event => {
              if (!["ArrowLeft", "ArrowRight", "Home", "End"].includes(event.key)) return;
              event.preventDefault();
              const next = tabs[event.key === "Home" ? 0 : event.key === "End" ? 1 : 1 - index].id;
              setTab(next);
              document.getElementById(`inspections-${next}-tab`)?.focus();
            }}
            className={`border-b-2 px-1 pb-3 font-display text-sm font-semibold focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-focus ${tab === id ? "border-ink text-ink" : "border-transparent text-ink-caption hover:text-ink"}`}
          >{label}</button>
        ))}
      </div>

      <section role="tabpanel" id="inspections-checklists-panel" aria-labelledby="inspections-checklists-tab" hidden={tab !== "checklists"}>
        <Card>
          <SectionHeading title={copy.checklistTemplates} count={templates.data?.items.length ?? 0} />
          <div className="p-5">
            {templates.isLoading ? <Skeleton className="h-24 w-full" /> : templates.isError ? (
              <Button variant="secondary" onClick={() => void templates.refetch()}>{copy.tryAgain}</Button>
            ) : !templates.data?.items.length ? (
              <EmptyState title={copy.noTemplates} description={copy.createAChecklistTemplateToRunInspections} />
            ) : (
              <ul className="divide-y divide-line-subtle">
                {templates.data.items.map(template => (
                  <li key={template.id} className="flex flex-wrap items-center justify-between gap-3 py-4 first:pt-0 last:pb-0">
                    <div className="min-w-0 flex-1 basis-60 break-words">
                      <div className="flex flex-wrap items-center gap-2">
                        <h3 className="font-medium">{template.name}</h3>
                        <Badge tone={template.archived ? "neutral" : "success"}>{template.archived ? copy.archived : copy.active}</Badge>
                      </div>
                      <p className="mt-1 text-sm text-ink-caption">
                        {template.items.map(item => item.required ? item.item_name : `${item.item_name} (${copy.optional})`).join(", ")}
                      </p>
                    </div>
                    {canManage && <div className="flex gap-2">
                      <Button size="sm" variant="secondary" disabled={updateTemplate.isPending} onClick={() => edit(template)}>{copy.edit}</Button>
                      <Button size="sm" variant="ghost" disabled={updateTemplate.isPending}
                        onClick={() => updateTemplate.mutate({ id: template.id, archived: !template.archived })}>
                        {template.archived ? copy.restore : copy.archive}
                      </Button>
                    </div>}
                  </li>
                ))}
              </ul>
            )}
            {!editor && updateTemplate.isError && <p role="alert" className="text-danger">{copy.saveError}</p>}
          </div>
        </Card>
      </section>
      <section role="tabpanel" id="inspections-history-panel" aria-labelledby="inspections-history-tab" hidden={tab !== "history"} className="space-y-4">
        <InstrumentBand>
          <div className="grid grid-cols-2 gap-4 p-5 sm:grid-cols-4">
            <Stat label={copy.runsLogged} value={runs.length.toLocaleString()} />
            <Stat label={copy.completed} value={completed.toLocaleString()} />
            <Stat label={copy.inProgress} value={inProgress.toLocaleString()} />
            <Stat label={copy.runsWithFailures} value={failedRuns.toLocaleString()} />
          </div>
        </InstrumentBand>

        <Card className="flex h-full flex-col">
          <SectionHeading title={copy.inspectionHistory} count={runs.length} />
          <div className="flex-1 p-5">
            {inspectionsLoading ? (
              <Skeleton className="h-32 w-full" />
            ) : inspectionsError ? (
              <div role="alert">
                <p className="text-sm text-danger">{copy.inspectionHistoryCouldNotBeLoaded}</p>
                <Button className="mt-3" variant="secondary" size="sm" onClick={() => void refetchInspections()}>{copy.tryAgain}</Button>
              </div>
            ) : runs.length === 0 ? (
              <EmptyState
                title={copy.noInspectionsYet}
                description={copy.driversStartPreTripAndPostTripChecks}
              />
            ) : (
              <Table aria-label={copy.inspectionHistory}>
                <TableHead>
                  <TableRow>
                    <TableHeadCell>{copy.vehicle}</TableHeadCell>
                    <TableHeadCell>{copy.inspection}</TableHeadCell>
                    <TableHeadCell>{copy.status}</TableHeadCell>
                  </TableRow>
                </TableHead>
                <TableBody>
                  {runs.map((inspection) => {
                    const failed = inspection.items.filter((item) => item.result === "not_ok");
                    const vehicleName = inspection.vehicle_name || inspection.vehicle_license_plate || formatMessage(copy.vehicle2, { vehicle_id: String(inspection.vehicle_id) });
                    return (
                      <TableRow key={inspection.id} id={`inspection-${inspection.id}`} className="align-top">
                        <TableCell>
                          <Link
                            href={`/vehicles/${inspection.vehicle_id}`}
                            className="font-medium text-link underline underline-offset-4 focus-visible:outline focus-visible:outline-2 focus-visible:outline-focus"
                          >
                            {vehicleName}
                          </Link>
                          {inspection.vehicle_license_plate && (
                            <p className="mt-1 text-xs text-ink-caption">{inspection.vehicle_license_plate}</p>
                          )}
                        </TableCell>
                        <TableCell>
                          {inspection.checklist && <p className="font-medium">{inspection.checklist.name}</p>}
                          <p className="text-xs capitalize">{lookupLabel(copy.types, inspection.inspection_type) ?? inspection.inspection_type.replaceAll("_", " ")}</p>
                          <p className="mt-1 text-xs text-ink-caption">
                            {inspection.driver_name && `${inspection.driver_name} · `}
                            {inspection.started_at ? formatDateTime(inspection.started_at) : "—"}
                          </p>
                          {failed.length > 0 && (
                            <p className="mt-1 text-xs text-danger">{formatMessage(copy.failed, { value: String(failed.map((item) => item.item_name).join(", ") ?? "") })}</p>
                          )}
                          <details className="mt-2 text-xs">
                            <summary className="cursor-pointer rounded text-link focus-visible:outline focus-visible:outline-2 focus-visible:outline-focus">
                              {copy.viewDetails}<span className="sr-only">{" "}{formatMessage(copy.for, { vehicleName: String(vehicleName ?? "") })}</span>
                            </summary>
                            <div className="mt-2 space-y-2">
                              <p className="font-medium">{vehicleName}{inspection.vehicle_license_plate ? ` (${inspection.vehicle_license_plate})` : ""}</p>
                              {inspection.completed_at && <p className="text-ink-caption">{formatMessage(copy.completed2, { dateTime: String(formatDateTime(inspection.completed_at) ?? "") })}</p>}
                              {inspection.items.length ? (
                                <ul className="space-y-2">
                                  {inspection.items.map((item, index) => (
                                    <li key={`${item.item_name}-${index}`}>
                                      <p className={item.result === "not_ok" ? "text-danger" : "text-ink"}>
                                        {item.item_name}: {item.result === "not_ok" ? copy.failed2 : copy.passed}
                                      </p>
                                      {item.notes && <p className="whitespace-pre-wrap text-ink-caption">{item.notes}</p>}
                                    </li>
                                  ))}
                                </ul>
                              ) : <p className="text-ink-caption">{copy.noChecklistResultsRecordedYet}</p>}
                              {inspection.notes && <p className="whitespace-pre-wrap text-ink-caption">{inspection.notes}</p>}
                            </div>
                          </details>
                        </TableCell>
                        <TableCell>
                          <Badge tone={inspectionStatusTone[inspection.status] ?? "neutral"}>
                            {lookupLabel(copy.statuses, inspection.status) ?? inspection.status.replaceAll("_", " ")}
                          </Badge>
                        </TableCell>
                      </TableRow>
                    );
                  })}
                </TableBody>
              </Table>
            )}
          </div>
        </Card>
      </section>
      {editor && <FleetModal open onClose={() => setEditor(null)}
        title={editor.id ? copy.editChecklist : copy.newInspectionTemplate}
        confirmLabel={editor.id ? copy.save : copy.create}
        loading={createTemplate.isPending || updateTemplate.isPending}
        onSubmit={() => void save()}>
        <div className="space-y-4">
          <Input required maxLength={100} label={copy.templateName} value={editor.name}
            onChange={event => setEditor({ ...editor, name: event.target.value })} />
          {editor.items.map((item, index) => (
            <div key={index} className="space-y-2 border-t border-line-subtle pt-3">
              <Input required maxLength={100} label={`${copy.item} ${index + 1}`} value={item.item_name}
                onChange={event => changeItem(index, { item_name: event.target.value })} />
              <div className="flex flex-wrap items-center gap-2">
                <label className="flex items-center gap-2 text-sm">
                  <input type="checkbox" checked={item.required} onChange={event => changeItem(index, { required: event.target.checked })} />
                  {copy.required}
                </label>
                <Button type="button" size="sm" variant="secondary" disabled={index === 0}
                  onClick={() => moveItem(index, -1)}>{copy.moveUp}</Button>
                <Button type="button" size="sm" variant="secondary" disabled={index === editor.items.length - 1}
                  onClick={() => moveItem(index, 1)}>{copy.moveDown}</Button>
                <Button type="button" size="sm" variant="ghost" disabled={editor.items.length === 1}
                  onClick={() => setEditor({ ...editor, items: editor.items.filter((_, i) => i !== index) })}>{copy.remove}</Button>
              </div>
            </div>
          ))}
          <Button type="button" variant="secondary" disabled={editor.items.length >= 100}
            onClick={() => setEditor({ ...editor, items: [...editor.items, { item_name: "", required: true }] })}>{copy.addItem}</Button>
          {error && <p role="alert" className="text-sm text-danger">{error}</p>}
        </div>
      </FleetModal>}
    </div>
  );
}
