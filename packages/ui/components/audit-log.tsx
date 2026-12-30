"use client";

import { useId, useCallback, useEffect, useRef, useState, type ReactNode } from "react";
import {
  accessLost, actionName, actionNames, auditCopy, auditQuery, auditSources, blankFilters, itemName, missingVehicle, roleName, sourceName,
  type AuditCopy, type AuditEntry, type AuditFilters, type AuditPage,
} from "../lib/audit";
import { AuditSheet } from "./audit-detail";
import { Badge } from "./badge";
import { Button } from "./button";
import { Card } from "./card";
import { EmptyState } from "./empty-state";
import { Input } from "./input";
import { PageHeader } from "./page-header";
import { Select } from "./select";
import { SkeletonTable } from "./skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeadCell, TableRow } from "./table";

type PageRequest = { filters: AuditFilters; cursors: string[] };
type Result = AuditPage & PageRequest & { loadedAt: string };

function FilterBar({ copy, busy, apply }: {
  copy: AuditCopy;
  busy: boolean;
  apply: (filters: AuditFilters) => void;
}) {
  const actionsId = useId();
  const actions = Object.entries(actionNames(copy));
  const [draft, setDraft] = useState(blankFilters);
  const [expanded, setExpanded] = useState(false);
  const update = (key: keyof AuditFilters, value: string) => setDraft({ ...draft, [key]: value });
  const extra = [draft.from, draft.to, draft.itemType, draft.action].filter(Boolean).length;

  return (
    <form className="space-y-4 border-b border-line-subtle p-4 [&_input]:min-w-0"
      onSubmit={(event) => {
        event.preventDefault();
        const action = actions.find(([, label]) => label === draft.action.trim())?.[0] ?? draft.action;
        apply({ ...draft, action });
      }}>
      <div className="grid min-w-0 gap-3 sm:grid-cols-2 xl:grid-cols-[1.5fr_1fr_1fr_auto] xl:items-end">
        <Input label={copy.search} type="search" value={draft.search} maxLength={120}
          onChange={(e) => update("search", e.target.value)} />
        <Input label={copy.username} value={draft.username} maxLength={120}
          onChange={(e) => update("username", e.target.value)} />
        <Select label={copy.source} placeholder={copy.allSources} value={draft.source}
          options={auditSources.map((value) => ({ value, label: sourceName(value, copy) }))}
          onChange={(value) => update("source", value)} />
        <div className="flex flex-wrap items-end gap-2">
          <Button type="submit" disabled={busy}>{copy.apply}</Button>
          <Button type="button" variant="secondary" aria-expanded={expanded} aria-controls="audit-filters"
            onClick={(event) => { if (!expanded || event.currentTarget.form?.reportValidity()) setExpanded(!expanded); }}>
            {expanded ? copy.fewer : copy.filters}{!expanded && extra > 0 ? ` (${extra})` : ""}
          </Button>
        </div>
      </div>
      <div id="audit-filters" hidden={!expanded}>
        <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
          <Input label={copy.from} type="date" max={draft.to || "9999-12-30"} value={draft.from}
            onChange={(e) => update("from", e.target.value)} />
          <Input label={copy.to} type="date" min={draft.from} max="9999-12-30" value={draft.to}
            onChange={(e) => update("to", e.target.value)} />
          <Input label={copy.action} list={actionsId} maxLength={120} value={draft.action} onChange={(e) => update("action", e.target.value)} />
          <datalist id={actionsId}>
            {actions.map(([code, label]) => <option key={code} value={label} />)}
          </datalist>
          <Input label={copy.itemType} maxLength={120} value={draft.itemType} onChange={(e) => update("itemType", e.target.value)} />
        </div>
      </div>
      {Object.values(draft).some(Boolean) && (
        <Button type="button" variant="ghost" size="sm" disabled={busy}
          onClick={() => { setDraft(blankFilters); apply(blankFilters); }}>{copy.clear}</Button>
      )}
    </form>
  );
}

function AuditRows({ entries, copy, fleet, open }: {
  entries: AuditEntry[];
  copy: AuditCopy;
  fleet: boolean;
  open: (entry: AuditEntry, button: HTMLButtonElement) => void;
}) {
  const vehicleColumn = fleet || entries.some((entry) => entry.vehicle);
  return (
    <>
      <div className="hidden lg:block">
        <Table className="min-w-[55rem]">
          <TableHead className="bg-panel">
            <TableRow>
              <TableHeadCell>{copy.time}</TableHeadCell>
              <TableHeadCell>{copy.username} · {copy.role}</TableHeadCell>
              {vehicleColumn && <TableHeadCell>{copy.vehicle}</TableHeadCell>}
              <TableHeadCell>{copy.action}</TableHeadCell>
              <TableHeadCell>{copy.item}</TableHeadCell>
              <TableHeadCell>{copy.source}</TableHeadCell>
              <TableHeadCell>{copy.detail}</TableHeadCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {entries.map((entry) => (
              <TableRow key={entry.id} className="cursor-pointer [overflow-wrap:anywhere] focus-within:bg-panel"
                onClick={(event) => open(entry, event.currentTarget.querySelector("button")!)}>
                <TableCell>
                  <button className="whitespace-nowrap rounded-sm text-left font-mono text-xs text-link focus-visible:outline-2 focus-visible:outline-focus"
                    type="button" aria-haspopup="dialog" aria-label={`${copy.detail} #${entry.id} · ${entry.at}`}>
                    {entry.at.slice(0, 10)}<br />{entry.at.slice(11, 19)}
                  </button>
                </TableCell>
                <TableCell className="max-w-44">
                  {entry.username ?? copy.missing}
                  {entry.role !== entry.username && <span className="block text-xs text-ink-caption">{roleName(entry.role, copy)}</span>}
                </TableCell>
                {vehicleColumn && (
                  <TableCell className="max-w-40">
                    {entry.vehicle ? <>{entry.vehicle.name}<span className="block font-mono text-xs text-ink-caption">{entry.vehicle.licensePlate}</span></> : missingVehicle(entry, copy)}
                  </TableCell>
                )}
                <TableCell><Badge tone="info">{actionName(entry.action, copy)}</Badge></TableCell>
                <TableCell className="min-w-28 max-w-48">
                  {entry.itemLabel}
                  {!entry.itemLabel.startsWith(entry.itemType + " ") && <span className="block text-xs text-ink-caption">{entry.itemType}</span>}
                </TableCell>
                <TableCell className="min-w-24">{sourceName(entry.source, copy)}</TableCell>
                <TableCell className="min-w-36 max-w-72"><span className="line-clamp-3 text-ink-muted">{entry.summary}</span></TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
      <ul className="divide-y divide-line-subtle lg:hidden">
        {entries.map((entry) => (
          <li key={entry.id}>
            <button type="button" aria-haspopup="dialog" onClick={(event) => open(entry, event.currentTarget)}
              className="flex w-full flex-col gap-2 p-4 text-left text-sm [overflow-wrap:anywhere] hover:bg-panel focus-visible:outline-focus">
              <span className="flex w-full flex-wrap items-center justify-between gap-2">
                <time className="font-mono text-xs text-ink-caption">{entry.at.slice(0, 19).replace("T", " ")} UTC</time>
                <Badge tone="info">{actionName(entry.action, copy)}</Badge>
              </span>
              <span className="font-semibold">{itemName(entry)}</span>
              {entry.vehicle ? <span>{entry.vehicle.name} · {entry.vehicle.licensePlate}</span>
                : fleet && <span>{copy.vehicle} · {missingVehicle(entry, copy)}</span>}
              <span className="text-ink-muted">{entry.summary}</span>
              <span className="text-xs text-ink-caption">
                {Array.from(new Set([entry.username ?? copy.missing, roleName(entry.role, copy), sourceName(entry.source, copy)])).join(" · ")}
              </span>
            </button>
          </li>
        ))}
      </ul>
    </>
  );
}

export function AuditLog({ path, get, copy = auditCopy, guide, fleet = false }: {
  path: string;
  get: <T>(path: string) => Promise<T>;
  copy?: AuditCopy;
  guide?: ReactNode;
  fleet?: boolean;
}) {
  const list = useRef<HTMLDivElement>(null);
  const [request, setRequest] = useState<PageRequest>({ filters: blankFilters, cursors: [] });
  const [result, setResult] = useState<Result | null>(null);
  const [status, setStatus] = useState<"loading" | "ready" | "error" | "denied">("loading");
  const [selected, setSelected] = useState<AuditEntry | null>(null);
  const deny = useCallback(() => {
    setSelected(null);
    setResult(null);
    setStatus("denied");
  }, []);

  useEffect(() => {
    let active = true;
    const query = auditQuery(request.filters, request.cursors.at(-1));
    get<AuditPage>(query ? `${path}?${query}` : path).then((data) => {
      if (!active) return;
      if ((list.current?.getBoundingClientRect().top ?? 0) < 0) {
        list.current?.scrollIntoView({ block: "start" });
      }
      setResult({ ...data, ...request, loadedAt: new Date().toISOString() });
      setStatus("ready");
    }).catch((error) => {
      if (!active) return;
      if (accessLost(error)) deny();
      else setStatus("error");
    });
    return () => { active = false; };
  }, [get, path, request, deny]);

  function load(filters: AuditFilters, cursors: string[] = []) {
    setStatus("loading");
    setRequest({ filters, cursors });
  }

  function open(entry: AuditEntry, button: HTMLButtonElement) {
    if (status === "loading") return;
    button.focus({ preventScroll: true });
    setSelected(entry);
  }

  if (status === "denied") return <p role="alert">{copy.denied}</p>;
  const busy = status === "loading";
  const filtered = result && Boolean(auditQuery(result.filters));
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={copy.title} titleAccessory={guide} description={copy.description}
        actions={<>
          {result && <span role="status" className="text-xs text-ink-caption">{copy.updated} · {result.loadedAt.slice(11, 19)} UTC</span>}
          <Button variant="secondary" disabled={busy} onClick={() => load(request.filters)}>
            <svg aria-hidden="true" className={`size-4 ${busy ? "motion-safe:animate-spin" : ""}`} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M20 4v6h-6M4 20v-6h6M20 10a8.25 8.25 0 0 0-15-3M4 14a8.25 8.25 0 0 0 15 3" />
            </svg>
            {copy.refresh}
          </Button>
        </>} />
      <Card className="overflow-hidden">
        <FilterBar copy={copy} apply={load} busy={busy} />
        {status === "error" && (
          <div role="alert" className="flex items-center justify-between gap-3 bg-danger-dim p-4 text-sm text-danger">
            {result ? copy.refreshError : copy.error}
            <Button variant="secondary" size="sm" onClick={() => load(request.filters, request.cursors)}>{copy.retry}</Button>
          </div>
        )}
        <div ref={list} className="scroll-mt-20" aria-busy={busy}>
          {!result && busy && <div role="status" className="p-5"><span className="sr-only">{copy.loading}</span><SkeletonTable /></div>}
          {result && (result.items.length ? (
            <AuditRows copy={copy} entries={result.items} fleet={fleet} open={open} />
          ) : (
            <EmptyState title={filtered ? copy.noMatches : copy.noData}
              description={filtered ? copy.matchesHint : copy.emptyHint} />
          ))}
        </div>
        {result && (
          <div className="flex flex-wrap items-center justify-between gap-4 border-t border-line-subtle px-4 py-3 text-xs text-ink-caption">
            <span>{result.earliestAt && `${copy.earlier} ${result.earliestAt.slice(0, 10)}. `}{copy.partial}</span>
            {(result.nextCursor || result.cursors.length > 0) && (
              <div className="flex flex-wrap items-center gap-3">
                <Button variant="secondary" size="sm" disabled={status !== "ready" || !result.cursors.length}
                  onClick={() => load(result.filters, result.cursors.slice(0, -1))}>{copy.newer}</Button>
                <span aria-live="polite">{copy.page} {result.cursors.length + 1}</span>
                <Button variant="secondary" size="sm" disabled={status !== "ready" || !result.nextCursor}
                  onClick={() => result.nextCursor && load(result.filters, [...result.cursors, result.nextCursor])}>{copy.older}</Button>
              </div>
            )}
          </div>
        )}
      </Card>
      {selected && <AuditSheet entry={selected} path={path} get={get} copy={copy}
        fleet={fleet} onDenied={deny} onClose={() => setSelected(null)} />}
    </div>
  );
}
