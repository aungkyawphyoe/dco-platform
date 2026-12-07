"use client";

import Link from "next/link";
import { useRef, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Button } from "@dco/ui/components/button";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Input } from "@dco/ui/components/input";
import { Modal } from "@dco/ui/components/modal";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { apiGet, apiPost } from "@/lib/api/client";
import type { components } from "@/lib/api/schema";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import { ErpReference } from "./erp-reference";

const route = "/settings/integrations";
const referenceUrl = `${route}?view=reference`;
const linkStyle = "rounded-sm text-link underline underline-offset-4 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus";
type Connection = components["schemas"]["ErpConnection"];
type Reference = components["schemas"]["ErpReference"];
type Action = { kind: "create" } | { kind: "rotate"; connection: Connection } | { kind: "revoke"; connection: Connection } |
  { kind: "retire"; connection: Connection; key: Connection["keys"][number]; replacementUsed: boolean };
const labels = { create: "Create connection", rotate: "Replace key", revoke: "Revoke connection", retire: "Retire previous key" };
const time = new Intl.DateTimeFormat(undefined, { dateStyle: "medium", timeStyle: "short" });
const zone = time.resolvedOptions().timeZone;

function activeKeys(connection: Connection) {
  return connection.revokedAt ? [] : connection.keys.filter(key => !key.revokedAt && Date.parse(key.expiresAt) > Date.now());
}

export function ErpIntegrations({ reference }: { reference: boolean }) {
  const orgId = useOrgId();
  const role = useOrgRole();
  if (!orgId || (role !== "org_admin" && role !== "org_manager")) {
    return <p role="status">ERP integrations are available to fleet admins and managers.</p>;
  }
  return <Workspace key={`${orgId}:${role}:${reference}`} orgId={orgId} admin={role === "org_admin"} reference={reference} />;
}

function Workspace({ orgId, admin, reference }: { orgId: string; admin: boolean; reference: boolean }) {
  const path = `/organizations/${orgId}/erp`;
  const showReference = reference || !admin;
  const config = useQuery({ queryKey: ["erp-reference", orgId], queryFn: () => apiGet<Reference>(`${path}/reference`) });
  return <div className="space-y-5">
    <Link href="/settings" className={linkStyle}>Settings</Link>
    <FleetGuideHeader guide="erp" title="ERP integrations" description="Manage read-only access to recorded fleet expenses." />
    {admin && <nav aria-label="ERP integrations" className="flex gap-5 border-b border-line-subtle">
      {[["Connections", route, !showReference], ["API reference", referenceUrl, showReference]].map(([label, url, active]) =>
        <Link key={String(url)} href={String(url)} aria-current={active ? "page" : undefined}
          className={`border-b-2 px-1 pb-2 focus-visible:outline-2 focus-visible:outline-focus ${active ? "border-gold font-semibold text-ink" : "border-transparent text-ink-muted"}`}>{label}</Link>)}
    </nav>}
    {config.isPending ? <p role="status">Loading ERP integrations…</p> :
      config.isError ? <div role="alert">Could not load ERP settings. <Button onClick={() => void config.refetch()}>Retry</Button></div> :
      showReference ? <ErpReference config={config.data} /> : <Connections path={path} config={config.data} />}
  </div>;
}

function Connections({ path, config }: { path: string; config: Reference }) {
  const query = useQuery({ queryKey: ["erp-connections", path],
    queryFn: () => apiGet<components["schemas"]["ErpConnectionList"]>(`${path}/connections`), refetchInterval: 30_000 });
  const [selected, setSelected] = useState<string>();
  const [action, setAction] = useState<Action>();
  const [name, setName] = useState("");
  const [secret, setSecret] = useState<string>();
  const [busy, setBusy] = useState(false);
  const submitting = useRef(false);
  const detailHeading = useRef<HTMLHeadingElement>(null);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [copyStatus, setCopyStatus] = useState("");
  const connection = query.data?.items.find(item => item.id === selected);
  const active = connection ? activeKeys(connection) : [];
  const close = () => {
    if (submitting.current) return;
    const hadSecret = Boolean(secret);
    setSecret(undefined); setAction(undefined); setError(""); setCopyStatus("");
    if (hadSecret) requestAnimationFrame(() => detailHeading.current?.focus());
  };
  const open = (next: Action) => { setName(""); setError(""); setNotice(""); setAction(next); };
  async function submit() {
    if (!action || submitting.current) return;
    if (action.kind === "create" && !name.trim()) { setError("Enter a system name."); return; }
    submitting.current = true;
    setBusy(true); setError("");
    let response;
    try {
      const base = `${path}/connections`;
      if (action.kind === "create") response = await apiPost<components["schemas"]["ErpIssuedKey"]>(base, { name });
      else if (action.kind === "rotate") response = await apiPost<components["schemas"]["ErpIssuedKey"]>(`${base}/${action.connection.id}/rotate`);
      else {
        const suffix = action.kind === "revoke" ? "revoke" : `keys/${action.key.id}/retire`;
        await apiPost(`${base}/${action.connection.id}/${suffix}`);
        setAction(undefined);
        setNotice(action.kind === "revoke" ? "Connection revoked." : "Previous key retired.");
      }
      if (response) { setSecret(response.secret); setSelected(response.connectionId); }
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : "Could not confirm the change.");
      setNotice("The connection list will refresh. Check its status before retrying.");
    } finally {
      await query.refetch();
      submitting.current = false;
      setBusy(false);
    }
  }

  return <>
    {notice && <p role="status">{notice}</p>}
    {query.isPending ? <p role="status">Loading connections…</p> :
      query.isError ? <div role="alert">Could not refresh connections. <Button onClick={() => void query.refetch()}>Retry</Button></div> :
      connection ? <section className="space-y-4">
        <Button variant="secondary" onClick={() => setSelected(undefined)}>All connections</Button>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 ref={detailHeading} tabIndex={-1} className="font-display text-xl font-semibold">{connection.name}</h2>
            <p className="text-sm text-ink-muted">{config.organization_name} · All branches · {zone}</p>
          </div>
          {!connection.revokedAt && <Button variant="secondary" onClick={() => open({ kind: "revoke", connection })}>Revoke connection</Button>}
        </div>
        <ul className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
          {connection.keys.map(key => <li key={key.id} className="grid gap-2 p-4 sm:grid-cols-3">
            <div><span className="font-mono">…{key.id.slice(-4)}</span>
              <p className="text-sm text-ink-muted">{key.revokedAt ? "Revoked" : key.id === active[1]?.id ? "Previous key" :
                active.some(item => item.id === key.id) ? active.length === 2 ? "Replacement key" : "Active" : "Expired"}</p></div>
            <div className="text-sm"><p className="font-medium">Last successful use</p>{key.lastUsedAt ? time.format(new Date(key.lastUsedAt)) : "Never used"}</div>
            <div className="text-sm"><p className="font-medium">Expires</p>{time.format(new Date(key.expiresAt))}
              <p className="text-ink-muted">Created {time.format(new Date(key.createdAt))}</p></div>
          </li>)}
        </ul>
        <p className="text-sm text-ink-muted">Last use records a successful API request. Confirm the import in your ERP.</p>
        {connection.revokedAt ? <p role="status">Connection revoked</p> :
          active.length === 2 ? <Button onClick={() => open({ kind: "retire", connection, key: active[1], replacementUsed: Boolean(active[0].lastUsedAt) })}>Retire previous key</Button> :
          <Button onClick={() => open({ kind: "rotate", connection })}>Replace key</Button>}
        <p><Link className={linkStyle} href={referenceUrl}>View API reference</Link></p>
      </section> :
      query.data.items.length === 0 ? <EmptyState title="No ERP connections" description="Create a connection when your ERP is ready to read fleet expenses."
        action={<div className="flex flex-wrap items-center justify-center gap-3"><Button onClick={() => open({ kind: "create" })}>Create connection</Button><Link className={linkStyle} href={referenceUrl}>View API reference</Link></div>} /> :
      <section className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 className="font-display text-xl font-semibold">Connections</h2>
          <Button onClick={() => open({ kind: "create" })}>Create connection</Button>
        </div>
        <ul className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
          {query.data.items.map(item => {
            const usable = activeKeys(item);
            const latestUse = item.keys.map(key => key.lastUsedAt ?? "").sort().at(-1);
            const expiry = usable[0]?.expiresAt ?? item.keys[0]?.expiresAt;
            return <li key={item.id} className="grid gap-2 p-4 sm:grid-cols-[minmax(8rem,2fr)_1fr_1fr_auto] sm:items-center">
              <div className="break-words"><p className="font-medium">{item.name}</p>
                <p className="text-sm text-ink-muted">{item.revokedAt ? "Revoked" : usable.length > 1 ? "Rotating" : usable.length ? "Active" : "Expired"}</p></div>
              <div className="text-sm"><p className="font-medium">Last key use</p>{latestUse ? time.format(new Date(latestUse)) : "Never used"}</div>
              <div className="text-sm"><p className="font-medium">Expires</p>{expiry ? time.format(new Date(expiry)) : "Unavailable"}</div>
              <Button variant="secondary" size="sm" aria-label={`Manage ${item.name}`} onClick={() => setSelected(item.id)}>Manage</Button>
            </li>;
          })}
        </ul>
        <p className="text-sm text-ink-muted">Times shown in {zone}.</p>
      </section>}
    {action && <Modal open onClose={close} title={secret ? "Save your API key" : labels[action.kind]} loading={busy}
      destructive={!secret && (action.kind === "retire" || action.kind === "revoke")}
      confirmLabel={action.kind === "create" ? "Generate API key" : labels[action.kind]}
      onSubmit={secret ? undefined : () => void submit()}
      footer={secret ? <Button onClick={close} disabled={busy}>Done</Button> : undefined}>
      {secret ? <div className="space-y-3">
        <p>Save this key in your ERP server’s secret store before closing.</p>
        <Input label="API key" value={secret} readOnly onFocus={event => event.target.select()} autoComplete="off" spellCheck={false} />
        <Button variant="secondary" onClick={async () => {
          try { await navigator.clipboard.writeText(secret); setCopyStatus("Key copied."); }
          catch { setCopyStatus("Select the key and copy it manually."); }
        }}>Copy key</Button>
        {copyStatus && <p role="status">{copyStatus}</p>}
      </div> : <div className="space-y-3">
        {action.kind === "create" && <>
          <Input label="System name" placeholder="Finance ERP" value={name} maxLength={100} onChange={event => setName(event.target.value)} />
          <p>Access covers recorded expenses across all branches of <strong>{config.organization_name}</strong>, including vehicle IDs and labels. The key expires after {config.key_days} days.</p>
          <Link className={linkStyle} href={referenceUrl}>View the available fields</Link>
        </>}
        {action.kind === "rotate" && <p>Issue a replacement key for {action.connection.name}. Any current key stays valid until its expiry or for {config.overlap_hours} hours, whichever comes first. The ERP keeps its sync position.</p>}
        {action.kind === "revoke" && <p>All keys for {action.connection.name} stop working immediately. Other connections continue to work.</p>}
        {action.kind === "retire" && <p>Requests from {action.connection.name} using key …{action.key.id.slice(-4)} will fail immediately. {action.replacementUsed ? "The replacement has been used." : "The replacement has never been used."}</p>}
        {error && <p role="alert" className="text-danger">{error}</p>}
      </div>}
    </Modal>}
  </>;
}
