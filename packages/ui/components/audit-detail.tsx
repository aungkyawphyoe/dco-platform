"use client";

import { useEffect, useLayoutEffect, useRef, useState } from "react";
import {
  accessLost, actionName, changeValue, itemName, missingVehicle, roleName, sourceName,
  type AuditCopy, type AuditDetail, type AuditEntry,
} from "../lib/audit";
import { Button } from "./button";
import { SkeletonTable } from "./skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeadCell, TableRow } from "./table";

function timestamp(at: string) {
  return at.replace("T", " ").replace(/Z$/, "");
}

function Fact({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <dt className="text-xs text-ink-caption">{label}</dt>
      <dd className="mt-1 [overflow-wrap:anywhere]">{value}</dd>
    </div>
  );
}

function EntryDetails({ data, copy, open, fleet }: {
  fleet: boolean;
  data: AuditDetail;
  copy: AuditCopy;
  open: (entry: AuditEntry) => void;
}) {
  return (
    <div className="space-y-6 p-5 text-sm sm:p-6">
      <div>
        <p className="font-medium text-gold">{actionName(data.action, copy)} · {data.itemType}</p>
        <h3 className="mt-1 font-display text-xl font-semibold [overflow-wrap:anywhere]">{data.itemLabel}</h3>
        <p className="mt-1 text-ink-muted [overflow-wrap:anywhere]">{data.summary}</p>
      </div>
      <dl className="grid grid-cols-2 gap-4">
        <Fact label={copy.time} value={timestamp(data.at)} />
        <Fact label={copy.source} value={sourceName(data.source, copy)} />
        <Fact label={copy.username} value={data.username ?? copy.missing} />
        <Fact label={copy.role} value={roleName(data.role, copy)} />
        {(fleet || data.vehicle) && <Fact label={copy.vehicle} value={data.vehicle
          ? `${data.vehicle.name} · ${data.vehicle.licensePlate}` : missingVehicle(data, copy)} />}
        {data.occurredAt && <Fact label={copy.deviceTime} value={timestamp(data.occurredAt)} />}
        {data.reason && <Fact label={copy.reason} value={data.reason} />}
      </dl>
      <section>
        <h3 className="mb-2 font-display text-base font-semibold">{copy.changes}</h3>
        {data.changes.length === 0 ? <p className="text-ink-caption">{copy.missing}</p> : (
          <div className="rounded-md border border-line-subtle">
            <Table className="table-fixed [overflow-wrap:anywhere]">
              <TableHead className="bg-panel">
                <TableRow>
                  <TableHeadCell>{copy.field}</TableHeadCell>
                  <TableHeadCell>{copy.before}</TableHeadCell>
                  <TableHeadCell>{copy.after}</TableHeadCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {data.changes.map((change) => (
                  <TableRow key={change.field} className="last:border-0">
                    <TableCell>{change.field}</TableCell>
                    <TableCell><span className="text-ink-caption">{changeValue(change.before, data.action, "before", copy)}</span></TableCell>
                    <TableCell className="font-medium">{changeValue(change.after, data.action, "after", copy)}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </div>
        )}
      </section>
      {data.related.length > 0 && (
        <section>
          <h3 className="mb-2 font-display text-base font-semibold">{copy.related}</h3>
          <ol className="divide-y divide-line-subtle">
            {data.related.map((entry) => (
              <li key={entry.id}>
                <button type="button" onClick={() => open(entry)}
                  className="w-full rounded-sm py-3 text-left hover:bg-panel focus-visible:outline-focus">
                  <span className="block text-xs text-ink-caption">{timestamp(entry.at)} UTC · {sourceName(entry.source, copy)}</span>
                  <span className="mt-1 block text-link [overflow-wrap:anywhere]">{actionName(entry.action, copy)} · {itemName(entry)}</span>
                </button>
              </li>
            ))}
          </ol>
        </section>
      )}
      <dl className="space-y-3 border-t border-line-subtle pt-4 font-mono text-xs text-ink-muted">
        <Fact label={copy.eventId} value={data.id} />
        <Fact label={copy.itemId} value={data.itemId} />
        {data.operationId && <Fact label={copy.operationId} value={data.operationId} />}
      </dl>
    </div>
  );
}

export function AuditSheet({ entry, path, get, copy, fleet, onClose, onDenied }: {
  fleet: boolean;
  entry: AuditEntry;
  path: string;
  get: <T>(path: string) => Promise<T>;
  copy: AuditCopy;
  onClose: () => void;
  onDenied: () => void;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [selected, setSelected] = useState(entry);
  const [detail, setDetail] = useState<AuditDetail | null>(null);
  const [failure, setFailure] = useState<"missing" | "error" | null>(null);

  useLayoutEffect(() => {
    const sheet = dialog.current!;
    sheet.showModal();
    return () => sheet.close();
  }, []);

  useEffect(() => {
    let active = true;
    const sheet = dialog.current!;
    sheet.scrollTop = 0;
    sheet.querySelector("button")?.focus({ preventScroll: true });
    get<AuditDetail>(`${path}/${encodeURIComponent(selected.id)}`).then((result) => {
      if (active) setDetail(result);
    }).catch((error) => {
      if (!active) return;
      if (accessLost(error)) onDenied();
      else setFailure(error?.status === 404 ? "missing" : "error");
    });
    return () => { active = false; };
  }, [get, path, selected, onDenied]);

  function open(next: AuditEntry) {
    setFailure(null);
    setDetail(null);
    setSelected({ ...next });
  }

  return (
    <dialog ref={dialog} aria-labelledby="audit-detail-title"
      onCancel={(event) => { event.preventDefault(); onClose(); }}
      onClick={(event) => { if (event.target === event.currentTarget) onClose(); }}
      className="fixed inset-y-0 right-0 left-auto m-0 h-dvh max-h-none w-full max-w-xl overflow-y-auto overscroll-contain border-l border-line-subtle bg-card p-0 text-ink backdrop:bg-overlay">
      <div className="min-h-full">
        <div className="sticky top-0 flex items-center justify-between gap-2 border-b border-line-subtle bg-card px-5 py-4 sm:px-6">
          <h2 className="font-display text-lg font-semibold" id="audit-detail-title">{copy.detail} #{selected.id}</h2>
          <Button size="sm" variant="secondary" onClick={onClose}>{copy.close}</Button>
        </div>
        {failure ? (
          <div role="alert" className="space-y-3 p-6">
            <p>{failure === "missing" ? copy.unavailable : copy.error}</p>
            {failure === "error" && <Button size="sm" variant="secondary" onClick={() => open(selected)}>{copy.retry}</Button>}
          </div>
        ) : detail ? <EntryDetails data={detail} fleet={fleet} copy={copy} open={open} /> : (
          <div role="status" className="p-6"><span className="sr-only">{copy.loading}</span><SkeletonTable rows={5} cols={2} /></div>
        )}
      </div>
    </dialog>
  );
}
