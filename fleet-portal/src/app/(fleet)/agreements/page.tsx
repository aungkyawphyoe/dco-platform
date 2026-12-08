"use client";

import type { Dictionary } from "@/i18n/types";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import { useState, type FormEvent } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Button } from "@dco/ui/components/button";
import { Badge } from "@dco/ui/components/badge";
import { Table, TableBody, TableCell, TableHead, TableHeadCell, TableRow } from "@dco/ui/components/table";
import { ServiceDialog } from "@/components/maintenance/service-dialog";
import { Card } from "@dco/ui/components/card";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { Input } from "@dco/ui/components/input";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Select } from "@dco/ui/components/select";
import { apiDownload, apiGet, apiPost, apiPut } from "@/lib/api/client";
import { useMembers, useVehicles } from "@/lib/api/hooks";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

type Agreement = {
  id: string;
  kind: "insurance_policy" | "maintenance_agreement";
  responsibleMemberId: string | null;
  archivedAt: string | null;
};
type Attachment = { id: string; name: string; vehicleId: string };
type Term = {
  id: string;
  termNumber: number;
  provider: string;
  startsOn: string;
  endsOn: string;
  reminderLeadDays: number;
  documentId: string | null;
  document: (Attachment & { hasFile: boolean }) | null;
  vehicleIds: string[];
};
type Notice = { termId: string; endsOn: string; attemptedAt: string; sentAt: string | null };
type Mode = "create" | "edit" | "renew" | "owner" | "archive";

export default function AgreementsPage() {
  const copy = useFleetCopy("agreements");
  const orgId = useOrgId();
  const role = useOrgRole();
  if (!orgId || (role !== "org_admin" && role !== "org_manager")) {
    return <FleetGuideHeader guide="agreements" title={copy.agreements} description={copy.fleetAdminOrManagerAccessIsRequired} />;
  }
  return <Agreements key={orgId} orgId={orgId} admin={role === "org_admin"} />;
}

function Agreements({ orgId, admin }: { orgId: string; admin: boolean }) {
  const copy = useFleetCopy("agreements");
  const kinds = [
    { value: "insurance_policy", label: copy.insurancePolicy },
    { value: "maintenance_agreement", label: copy.maintenanceAgreement },
  ];
  const kindLabel = (kind: Agreement["kind"]) => kinds.find(option => option.value === kind)?.label ?? kind;
  const base = `/organizations/${orgId}/agreements`;
  const cache = useQueryClient();
  const [selected, setSelected] = useState("");
  const [mode, setMode] = useState<Mode | null>(null);
  const list = useQuery({ queryKey: [base], queryFn: () => apiGet<(Agreement & { currentProvider: string | null })[]>(base) });
  const detail = useQuery({
    queryKey: [base, selected],
    queryFn: () => apiGet<Agreement & { terms: Term[] }>(`${base}/${selected}`),
    enabled: Boolean(selected),
  });
  const download = useMutation({
    mutationFn: async ({ termId, name }: { termId: string; name: string }) => {
      const blob = await apiDownload(`${base}/${selected}/terms/${termId}/document`);
      const extension = { "application/pdf": ".pdf", "image/jpeg": ".jpg", "image/png": ".png", "image/heic": ".heic" }[blob.type];
      const url = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;
      link.download = extension && !name.toLowerCase().endsWith(extension) ? name + extension : name;
      link.click();
      setTimeout(() => URL.revokeObjectURL(url), 0);
    },
  });
  const notices = useQuery({
    queryKey: [base, selected, "deliveries"],
    queryFn: () => apiGet<Notice[]>(`${base}/${selected}/reminder-deliveries`),
    enabled: admin && Boolean(selected),
  });
  const settings = useQuery({
    queryKey: [base, "timezone"],
    queryFn: () => apiGet<{ timezone: string }>(`/organizations/${orgId}/analytics/settings`),
  });
  const members = useMembers(orgId);
  const vehicles = useVehicles(orgId);
  const agreement = detail.data;
  const current = agreement?.terms[0];
  const today = settings.data && new Intl.DateTimeFormat("en-CA", {
    timeZone: settings.data.timezone, year: "numeric", month: "2-digit", day: "2-digit",
  }).format(new Date());
  const owner = members.data?.items.find(member => member.member_id === agreement?.responsibleMemberId);
  const formOptions = mode && (mode === "create" || agreement) && {
    mode, base, orgId,
    agreement: mode === "create" ? undefined : agreement,
    current: mode === "create" ? undefined : current,
    onSave: async (id: string) => {
      setSelected(id);
      setMode(null);
      await cache.invalidateQueries({ queryKey: [base] });
    },
  };

  return <div className="flex flex-col gap-6">
    <FleetGuideHeader guide="agreements" title={copy.agreements} description={copy.trackInsurancePoliciesAndMaintenanceAgreements} actions={
      <Button onClick={() => setMode("create")}>{copy.newAgreement}</Button>
    } />
    <Card>
      <SectionHeading title={copy.fleetAgreements} count={list.data?.length} />
      {list.isPending ? (
        <div className="p-5" role="status" aria-label={copy.loadingAgreements}><SkeletonTable rows={3} cols={5} /></div>
      ) : list.isError ? (
        <div className="flex items-center gap-3 p-5" role="alert">
          <p className="text-sm text-danger">{errorText(copy, list.error)}</p>
          <Button size="sm" variant="secondary" onClick={() => void list.refetch()}>{copy.retry}</Button>
        </div>
      ) : list.data.length === 0 ? (
        <EmptyState
          title={copy.noAgreementsYet}
          description={copy.addAPolicyOrAgreementToTrackExpiry}
        />
      ) : <Table aria-label={copy.agreements}>
        <TableHead><TableRow>
          <TableHeadCell>{copy.provider}</TableHeadCell>
          <TableHeadCell>{copy.agreementType}</TableHeadCell>
          <TableHeadCell>{copy.responsibleMember}</TableHeadCell>
          <TableHeadCell>{copy.recordStatus}</TableHeadCell>
          <TableHeadCell className="text-right">{copy.action}</TableHeadCell>
        </TableRow></TableHead>
        <TableBody>{list.data.map(item => {
          const member = members.data?.items.find(candidate => candidate.member_id === item.responsibleMemberId);
          return <TableRow key={item.id}>
            <TableCell>
              <span className="block font-medium">{item.currentProvider ?? copy.providerUnavailable}</span>
              <span className="text-xs text-ink-caption">{item.id.slice(0, 8)}</span>
            </TableCell>
            <TableCell>{kindLabel(item.kind)}</TableCell>
            <TableCell>{member ? (member.status === "active" ? member.display_name || member.email : formatMessage(copy.inactiveMember, { name: member.display_name || member.email })) : item.responsibleMemberId ? copy.unavailable : copy.unassigned}</TableCell>
            <TableCell><Badge tone={item.archivedAt ? "neutral" : "info"}>{item.archivedAt ? copy.archived : copy.tracked}</Badge></TableCell>
            <TableCell className="text-right"><Button size="sm" variant="secondary" onClick={() => { download.reset(); setSelected(item.id); }}
              aria-label={formatMessage(copy.viewAgreement, { value: String(item.currentProvider ?? kindLabel(item.kind)), value2: String(item.id.slice(0, 8)) })}>{copy.view}</Button></TableCell>
          </TableRow>;
        })}</TableBody>
      </Table>}
    </Card>
    {formOptions && <AgreementForm key={`${mode}:${selected}`} {...formOptions} onCancel={() => setMode(null)} />}
    {selected && !mode && <ServiceDialog title={current?.provider ?? copy.agreementDetails} onClose={() => setSelected("")}>
      {detail.isPending && <p role="status">{copy.loadingAgreement}</p>}
      {detail.isError && <p role="alert">{errorText(copy, detail.error)} <Button onClick={() => void detail.refetch()}>{copy.retry}</Button></p>}
      {agreement && <div className="flex flex-col gap-4">
        <p className="flex flex-wrap items-center gap-2">{kindLabel(agreement.kind)} <Badge tone={agreement.archivedAt ? "neutral" : "info"}>{agreement.archivedAt ? copy.archived : current && today ? termStatus(current, today, copy) : copy.statusUnavailable}</Badge></p>
        <p>{copy.responsibleMember2}{" "}{members.isError ? copy.unavailable : owner ? (owner.status === "active" ? owner.display_name || owner.email : formatMessage(copy.inactiveMember, { name: owner.display_name || owner.email })) : members.isPending ? copy.loading : copy.unassigned}</p>
        {!agreement.archivedAt && <div className="flex flex-wrap gap-2">
          {current && <><Button variant="secondary" onClick={() => setMode("edit")}>{copy.editCurrentTerm}</Button>
            <Button onClick={() => setMode("renew")}>{copy.renew}</Button></>}
          {admin && <Button variant="secondary" onClick={() => setMode("owner")}>{copy.reassignOwner}</Button>}
          <Button variant="destructive" onClick={() => setMode("archive")}>{copy.archive}</Button>
        </div>}
        <h3 className="font-semibold">{copy.termHistory}</h3>
        <ul className="flex flex-col gap-3">
          {agreement.terms.map(term => <li key={term.id} className="border-t border-line-strong pt-3">
            <p>{formatMessage(copy.termTo, { termNumber: String(term.termNumber ?? ""), provider: String(term.provider ?? ""), startsOn: String(term.startsOn ?? ""), endsOn: String(term.endsOn ?? "") })}</p>
            <p>{formatMessage(copy.reminderLeadTimeDays, { reminderLeadDays: String(term.reminderLeadDays ?? "") })}</p>
            <p>{formatMessage(copy.vehicles, { value: String(term.vehicleIds.map(id => vehicles.data?.items.find(vehicle => vehicle.id === id)?.name ?? id).join(", ") ?? "") })}</p>
            {term.document?.hasFile && <Button variant="secondary" size="sm" disabled={download.isPending}
              onClick={() => download.mutate({ termId: term.id, name: term.document?.name ?? "agreement-document" })}>
              {formatMessage(copy.download, { name: String(term.document.name ?? "") })}
            </Button>}
            {term.document && !term.document.hasFile && <p>{term.document.name}{" "}{copy.noFileAttached}</p>}
            {term.documentId && !term.document && <p>{copy.linkedDocumentUnavailable}</p>}
            {download.isError && download.variables.termId === term.id && <p role="alert">{errorText(copy, download.error)}</p>}
          </li>)}
        </ul>
        {admin && <section>
          <h3 className="font-semibold">{copy.reminderDelivery}</h3>
          {notices.isPending && <p role="status">{copy.loadingDeliveryHistory}</p>}
          {notices.isError && <p role="alert">{errorText(copy, notices.error)}</p>}
          {notices.data?.length === 0 && <p>{copy.noDeliveryAttemptsYet}</p>}
          <ul>{notices.data?.map(notice => <li key={`${notice.termId}:${notice.endsOn}`}>
            {notice.sentAt ? copy.sent : copy.deliveryFailed}{" "}{formatMessage(copy.expiry, { endsOn: String(notice.endsOn ?? ""), value2: String(new Date(notice.attemptedAt).toLocaleString() ?? "") })}
          </li>)}</ul>
        </section>}
      </div>}
    </ServiceDialog>}
  </div>;
}

const errorText = (copy: Dictionary["agreements"], error: unknown) => error instanceof Error ? error.message : copy.theRequestFailed;

function termStatus(term: Term, today: string, copy: Dictionary["agreements"]) {
  if (today < term.startsOn) return copy.upcoming;
  if (today > term.endsOn) return copy.expired;
  const remaining = (Date.parse(term.endsOn) - Date.parse(today)) / 86_400_000;
  return remaining <= term.reminderLeadDays ? copy.renewalDue : copy.active;
}

function AgreementForm({ mode, base, agreement, current, orgId, onSave, onCancel }: {
  mode: Mode;
  base: string;
  agreement?: Agreement;
  current?: Term;
  orgId: string;
  onSave: (id: string) => Promise<void>;
  onCancel: () => void;
}) {
  const copy = useFleetCopy("agreements");
  const kinds = [
    { value: "insurance_policy", label: copy.insurancePolicy },
    { value: "maintenance_agreement", label: copy.maintenanceAgreement },
  ];
  const common = useFleetCopy("common");
  const [kind, setKind] = useState(kinds[0].value);
  const [memberId, setMemberId] = useState(agreement?.responsibleMemberId ?? "");
  const [provider, setProvider] = useState(current?.provider ?? "");
  const [startsOn, setStartsOn] = useState(mode === "edit" ? current?.startsOn ?? "" : "");
  const [endsOn, setEndsOn] = useState(mode === "edit" ? current?.endsOn ?? "" : "");
  const [leadDays, setLeadDays] = useState(String(current?.reminderLeadDays ?? ""));
  const [vehicleIds, setVehicleIds] = useState(current?.vehicleIds ?? []);
  const [attachment, setAttachment] = useState<Attachment | null>(() => mode === "edit" ? current?.document ?? null : null);
  const [missingDocumentId, setMissingDocumentId] = useState(mode === "edit" && !current?.document ? current?.documentId : null);
  const [documentVehicle, setDocumentVehicle] = useState(attachment?.vehicleId ?? "");
  const members = useMembers(orgId);
  const vehicles = useVehicles(orgId);
  const writesTerm = mode === "create" || mode === "edit" || mode === "renew";
  const documents = useQuery({
    queryKey: [base, "vehicle-documents", documentVehicle],
    queryFn: () => apiGet<{ id: string; name: string }[]>(`${base}/vehicle-documents/${documentVehicle}`),
    enabled: writesTerm && Boolean(documentVehicle),
  });
  const mutation = useMutation({
    mutationFn: async () => {
      const term = {
        provider, starts_on: startsOn, ends_on: endsOn, reminder_lead_days: Number(leadDays),
        vehicle_ids: vehicleIds, document_id: attachment?.id ?? missingDocumentId ?? undefined,
      };
      if (mode === "create") {
        return (await apiPost<Agreement>(base, { ...term, kind, responsible_member_id: memberId })).id;
      }
      if (!agreement) throw new Error(copy.chooseAnAgreement);
      const path = `${base}/${agreement.id}`;
      if (mode === "owner") await apiPut(`${path}/responsible-member`, { responsible_member_id: memberId });
      else if (mode === "archive") await apiPost(`${path}/archive`);
      else {
        const body = { ...term, expected_term_number: current?.termNumber };
        if (mode === "edit") await apiPut(`${path}/current-term`, body);
        else await apiPost(`${path}/renewals`, body);
      }
      return agreement.id;
    },
    onSuccess: onSave,
  });
  const title = { create: copy.newAgreement, edit: copy.editCurrentTerm, renew: copy.renewAgreement, owner: copy.reassignOwner, archive: copy.archiveAgreement }[mode];
  const needsMember = mode === "create" || mode === "owner";
  const activeMembers = members.data?.items.filter(member => member.status === "active") ?? [];
  const coveredVehicles = vehicles.data?.items.filter(vehicle => vehicleIds.includes(vehicle.id)) ?? [];
  function removeVehicle(vehicleId: string) {
    setVehicleIds(vehicleIds.filter(id => id !== vehicleId));
    if (attachment?.vehicleId === vehicleId) setAttachment(null);
    if (documentVehicle === vehicleId) setDocumentVehicle("");
  }
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    mutation.mutate();
  }

  return <ServiceDialog title={title} onClose={onCancel} busy={mutation.isPending}>
    <form onSubmit={submit} className="flex flex-col gap-4">
      {mode === "create" && <Select options={kinds} label={copy.agreementType} value={kind} onChange={setKind} />}
      {needsMember && <>
        <Select label={copy.responsibleMember} placeholder={copy.chooseAnActiveMember} value={memberId}
          options={activeMembers.map(member => ({ value: member.member_id, label: member.display_name || member.email }))}
          onChange={setMemberId} />
        {members.isError && <p role="alert">{errorText(copy, members.error)}</p>}
      </>}
      {writesTerm && <>
        <Input label={copy.provider} value={provider} onChange={e => setProvider(e.target.value)} required maxLength={200} />
        <div className="grid gap-4 sm:grid-cols-2">
          <Input type="date" label={copy.startDate} value={startsOn} onChange={e => setStartsOn(e.target.value)} required />
          <Input type="date" label={copy.expiryDate} value={endsOn} min={startsOn || undefined} onChange={e => setEndsOn(e.target.value)} required />
        </div>
        <Input type="number" label={copy.reminderLeadTimeInDays} min={1} max={2147483647} step={1}
          value={leadDays} onChange={e => setLeadDays(e.target.value)} required />
        <div className="flex flex-wrap gap-2">{[30, 60, 90].map(days => <Button key={days} type="button"
          variant="secondary" size="sm" aria-pressed={leadDays === String(days)} onClick={() => setLeadDays(String(days))}>{days}{" "}{copy.days}</Button>)}</div>
        <fieldset className="flex max-h-56 flex-col gap-2 overflow-auto">
          <legend className="font-semibold">{copy.coveredVehicles}</legend>
          {vehicles.isPending && <p role="status">{copy.loadingVehicles}</p>}
          {vehicles.isError && <p role="alert">{errorText(copy, vehicles.error)}</p>}
          {vehicles.data?.items.map(vehicle => <label key={vehicle.id} className="flex items-center gap-2">
            <input type="checkbox" checked={vehicleIds.includes(vehicle.id)} onChange={e => {
              if (e.target.checked) setVehicleIds([...vehicleIds, vehicle.id]);
              else removeVehicle(vehicle.id);
            }} />
            {vehicle.name} · {vehicle.license_plate}
          </label>)}
          {vehicleIds.filter(id => !vehicles.isPending && !vehicles.isError && !vehicles.data?.items.some(vehicle => vehicle.id === id)).map(id =>
            <label key={id} className="flex items-center gap-2"><input type="checkbox" checked
              onChange={() => removeVehicle(id)} />
              {formatMessage(copy.vehicleNoLongerInFleet, { value: String(id.slice(0, 8) ?? "") })}
            </label>)}
        </fieldset>
        {coveredVehicles.length > 0 && <Select label={copy.vehicleForDocumentLookup} value={documentVehicle}
          placeholder={copy.chooseACoveredVehicle} options={coveredVehicles.map(vehicle => ({ value: vehicle.id, label: vehicle.name }))}
          onChange={setDocumentVehicle} />}
        {documentVehicle && <>
          <Select label={copy.existingVehicleDocument} value={attachment?.vehicleId === documentVehicle ? attachment.id : ""}
            placeholder={documents.isPending ? copy.loadingDocuments : copy.chooseADocument}
            options={documents.data?.map(document => ({ value: document.id, label: document.name })) ?? []}
            onChange={id => {
              const selected = documents.data?.find(document => document.id === id);
              if (selected) {
                setAttachment({ ...selected, vehicleId: documentVehicle });
                setMissingDocumentId(null);
              }
            }} />
          {documents.isError && <p role="alert">{errorText(copy, documents.error)}</p>}
        </>}
        {(attachment || missingDocumentId) && <p>
          {attachment?.name ?? copy.linkedDocumentUnavailable2}
          <Button type="button" variant="ghost" onClick={() => { setAttachment(null); setMissingDocumentId(null); }}>{copy.remove}</Button>
        </p>}
      </>}
      {mode === "archive" && <p>{copy.archiveThisAgreementAndRetainItsTermHistory}</p>}
      {mutation.isError && <p role="alert">{errorText(copy, mutation.error)}</p>}
      <div className="flex gap-2">
        <Button type="submit" variant={mode === "archive" ? "destructive" : "primary"}
          disabled={mutation.isPending || (needsMember && !activeMembers.some(member => member.member_id === memberId)) || (writesTerm && !coveredVehicles.length)}>
          {mutation.isPending ? copy.saving : mode === "archive" ? copy.archiveAgreement : copy.save}
        </Button>
        <Button type="button" variant="secondary" disabled={mutation.isPending} onClick={onCancel}>{common.cancel}</Button>
      </div>
    </form>
  </ServiceDialog>;
}
