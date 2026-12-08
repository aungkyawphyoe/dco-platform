"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import Link from "next/link";
import { useRef, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Button } from "@dco/ui/components/button";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Input } from "@dco/ui/components/input";
import { FleetModal } from "@/components/layout/fleet-modal";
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
const time = new Intl.DateTimeFormat(undefined, { dateStyle: "medium", timeStyle: "short" });
const zone = time.resolvedOptions().timeZone;

function activeKeys(connection: Connection) {
  return connection.revokedAt ? [] : connection.keys.filter(key => !key.revokedAt && Date.parse(key.expiresAt) > Date.now());
}

export function ErpIntegrations({ reference }: { reference: boolean }) {
  const copy = useFleetCopy("erpIntegrations");
  const orgId = useOrgId();
  const role = useOrgRole();
  if (!orgId || (role !== "org_admin" && role !== "org_manager")) {
    return <p role="status">{copy.erpIntegrationsAreAvailableToFleetAdminsAnd}</p>;
  }
  return <Workspace key={`${orgId}:${role}:${reference}`} orgId={orgId} admin={role === "org_admin"} reference={reference} />;
}

function Workspace({ orgId, admin, reference }: { orgId: string; admin: boolean; reference: boolean }) {
  const copy = useFleetCopy("erpIntegrations");
  const path = `/organizations/${orgId}/erp`;
  const showReference = reference || !admin;
  const config = useQuery({ queryKey: ["erp-reference", orgId], queryFn: () => apiGet<Reference>(`${path}/reference`) });
  return <div className="space-y-5">
    <Link href="/settings" className={linkStyle}>{copy.settings}</Link>
    <FleetGuideHeader guide="erp" title={copy.erpIntegrations} description={copy.manageReadOnlyAccessToRecordedFleetExpenses} />
    {admin && <nav aria-label={copy.erpIntegrations} className="flex gap-5 border-b border-line-subtle">
      {[[copy.connections, route, !showReference], [copy.apiReference, referenceUrl, showReference]].map(([label, url, active]) =>
        <Link key={String(url)} href={String(url)} aria-current={active ? "page" : undefined}
          className={`border-b-2 px-1 pb-2 focus-visible:outline-2 focus-visible:outline-focus ${active ? "border-gold font-semibold text-ink" : "border-transparent text-ink-muted"}`}>{label}</Link>)}
    </nav>}
    {config.isPending ? <p role="status">{copy.loadingErpIntegrations}</p> :
      config.isError ? <div role="alert">{copy.couldNotLoadErpSettings}{" "}<Button onClick={() => void config.refetch()}>{copy.retry}</Button></div> :
      showReference ? <ErpReference config={config.data} /> : <Connections path={path} config={config.data} />}
  </div>;
}

function Connections({ path, config }: { path: string; config: Reference }) {
  const copy = useFleetCopy("erpIntegrations");
  const labels = { create: copy.createConnection, rotate: copy.replaceKey, revoke: copy.revokeConnection, retire: copy.retirePreviousKey };
  const query = useQuery({ queryKey: ["erp-connections", path],
    queryFn: () => apiGet<components["schemas"]["ErpConnectionList"]>(`${path}/connections`), refetchInterval: 30_000 });
  const [selected, setSelected] = useState<string>();
  const [action, setAction] = useState<Action>();
  const [name, setName] = useState("");
  const [secret, setSecret] = useState<string>();
  const [busy, setBusy] = useState(false);
  const submitting = useRef(false);
  const detailHeading = useRef<HTMLHeadingElement>(null);
  const [error, setError] = useFleetMessageState("erpIntegrations", "");
  const [notice, setNotice] = useFleetMessageState("erpIntegrations", "");
  const [copyStatus, setCopyStatus] = useFleetMessageState("erpIntegrations", "");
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
    if (action.kind === "create" && !name.trim()) { setError({ key: "enterASystemName" }); return; }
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
        setNotice(action.kind === "revoke" ? { key: "connectionRevoked2" } : { key: "previousKeyRetired" });
      }
      if (response) { setSecret(response.secret); setSelected(response.connectionId); }
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : { key: "couldNotConfirmTheChange" });
      setNotice({ key: "theConnectionListWillRefreshCheckItsStatus" });
    } finally {
      await query.refetch();
      submitting.current = false;
      setBusy(false);
    }
  }

  return <>
    {notice && <p role="status">{notice}</p>}
    {query.isPending ? <p role="status">{copy.loadingConnections}</p> :
      query.isError ? <div role="alert">{copy.couldNotRefreshConnections}{" "}<Button onClick={() => void query.refetch()}>{copy.retry}</Button></div> :
      connection ? <section className="space-y-4">
        <Button variant="secondary" onClick={() => setSelected(undefined)}>{copy.allConnections}</Button>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 ref={detailHeading} tabIndex={-1} className="font-display text-xl font-semibold">{connection.name}</h2>
            <p className="text-sm text-ink-muted">{config.organization_name}{" "}{formatMessage(copy.allBranches, { zone: String(zone ?? "") })}</p>
          </div>
          {!connection.revokedAt && <Button variant="secondary" onClick={() => open({ kind: "revoke", connection })}>{copy.revokeConnection}</Button>}
        </div>
        <ul className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
          {connection.keys.map(key => <li key={key.id} className="grid gap-2 p-4 sm:grid-cols-3">
            <div><span className="font-mono">…{key.id.slice(-4)}</span>
              <p className="text-sm text-ink-muted">{key.revokedAt ? copy.revoked : key.id === active[1]?.id ? copy.previousKey :
                active.some(item => item.id === key.id) ? active.length === 2 ? copy.replacementKey : copy.active : copy.expired}</p></div>
            <div className="text-sm"><p className="font-medium">{copy.lastSuccessfulUse}</p>{key.lastUsedAt ? time.format(new Date(key.lastUsedAt)) : copy.neverUsed}</div>
            <div className="text-sm"><p className="font-medium">{copy.expires}</p>{time.format(new Date(key.expiresAt))}
              <p className="text-ink-muted">{formatMessage(copy.created, { value: String(time.format(new Date(key.createdAt)) ?? "") })}</p></div>
          </li>)}
        </ul>
        <p className="text-sm text-ink-muted">{copy.lastUseRecordsASuccessfulApiRequestConfirm}</p>
        {connection.revokedAt ? <p role="status">{copy.connectionRevoked}</p> :
          active.length === 2 ? <Button onClick={() => open({ kind: "retire", connection, key: active[1], replacementUsed: Boolean(active[0].lastUsedAt) })}>{copy.retirePreviousKey}</Button> :
          <Button onClick={() => open({ kind: "rotate", connection })}>{copy.replaceKey}</Button>}
        <p><Link className={linkStyle} href={referenceUrl}>{copy.viewApiReference}</Link></p>
      </section> :
      query.data.items.length === 0 ? <EmptyState title={copy.noErpConnections} description={copy.createAConnectionWhenYourErpIsReady}
        action={<div className="flex flex-wrap items-center justify-center gap-3"><Button onClick={() => open({ kind: "create" })}>{copy.createConnection}</Button><Link className={linkStyle} href={referenceUrl}>{copy.viewApiReference}</Link></div>} /> :
      <section className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 className="font-display text-xl font-semibold">{copy.connections}</h2>
          <Button onClick={() => open({ kind: "create" })}>{copy.createConnection}</Button>
        </div>
        <ul className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
          {query.data.items.map(item => {
            const usable = activeKeys(item);
            const latestUse = item.keys.map(key => key.lastUsedAt ?? "").sort().at(-1);
            const expiry = usable[0]?.expiresAt ?? item.keys[0]?.expiresAt;
            return <li key={item.id} className="grid gap-2 p-4 sm:grid-cols-[minmax(8rem,2fr)_1fr_1fr_auto] sm:items-center">
              <div className="break-words"><p className="font-medium">{item.name}</p>
                <p className="text-sm text-ink-muted">{item.revokedAt ? copy.revoked : usable.length > 1 ? copy.rotating : usable.length ? copy.active : copy.expired}</p></div>
              <div className="text-sm"><p className="font-medium">{copy.lastKeyUse}</p>{latestUse ? time.format(new Date(latestUse)) : copy.neverUsed}</div>
              <div className="text-sm"><p className="font-medium">{copy.expires}</p>{expiry ? time.format(new Date(expiry)) : copy.unavailable}</div>
              <Button variant="secondary" size="sm" aria-label={formatMessage(copy.manage2, { name: String(item.name) })} onClick={() => setSelected(item.id)}>{copy.manage}</Button>
            </li>;
          })}
        </ul>
        <p className="text-sm text-ink-muted">{formatMessage(copy.timesShownIn, { zone: String(zone ?? "") })}</p>
      </section>}
    {action && <FleetModal open onClose={close} title={secret ? copy.saveYourApiKey : labels[action.kind]} loading={busy}
      destructive={!secret && (action.kind === "retire" || action.kind === "revoke")}
      confirmLabel={action.kind === "create" ? copy.generateApiKey : labels[action.kind]}
      onSubmit={secret ? undefined : () => void submit()}
      footer={secret ? <Button onClick={close} disabled={busy}>{copy.done}</Button> : undefined}>
      {secret ? <div className="space-y-3">
        <p>{copy.saveThisKeyInYourErpServerS}</p>
        <Input label={copy.apiKey} value={secret} readOnly onFocus={event => event.target.select()} autoComplete="off" spellCheck={false} />
        <Button variant="secondary" onClick={async () => {
          try { await navigator.clipboard.writeText(secret); setCopyStatus({ key: "keyCopied" }); }
          catch { setCopyStatus({ key: "selectTheKeyAndCopyItManually" }); }
        }}>{copy.copyKey}</Button>
        {copyStatus && <p role="status">{copyStatus}</p>}
      </div> : <div className="space-y-3">
        {action.kind === "create" && <>
          <Input label={copy.systemName} placeholder={copy.financeErp} value={name} maxLength={100} onChange={event => setName(event.target.value)} />
          <p>{copy.accessCoversRecordedExpensesAcrossAllBranchesOf}{" "}<strong>{config.organization_name}</strong>{formatMessage(copy.includingVehicleIdsAndLabelsTheKeyExpires, { key_days: String(config.key_days ?? "") })}</p>
          <Link className={linkStyle} href={referenceUrl}>{copy.viewTheAvailableFields}</Link>
        </>}
        {action.kind === "rotate" && <p>{formatMessage(copy.issueAReplacementKeyForAnyCurrentKey, { name: String(action.connection.name ?? ""), overlap_hours: String(config.overlap_hours ?? "") })}</p>}
        {action.kind === "revoke" && <p>{formatMessage(copy.allKeysForStopWorkingImmediatelyOtherConnections, { name: String(action.connection.name ?? "") })}</p>}
        {action.kind === "retire" && <p>{formatMessage(copy.requestsFromUsingKeyWillFailImmediately, { name: String(action.connection.name ?? ""), value2: String(action.key.id.slice(-4) ?? "") })}{" "}{action.replacementUsed ? copy.theReplacementHasBeenUsed : copy.theReplacementHasNeverBeenUsed}</p>}
        {error && <p role="alert" className="text-danger">{error}</p>}
      </div>}
    </FleetModal>}
  </>;
}
