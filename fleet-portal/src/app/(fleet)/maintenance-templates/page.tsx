"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { useId, useState } from "react";
import Link from "next/link";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { ServiceDialog } from "@/components/maintenance/service-dialog";
import { useCreateServiceCatalogItem, useServiceCatalog } from "@/lib/api/hooks";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

export default function MaintenanceCatalogPage() {
  const copy = useFleetCopy("maintenanceTemplates");
  const orgId = useOrgId();
  const role = useOrgRole();
  const catalog = useServiceCatalog(orgId);
  const [search, setSearch] = useState("");
  const [adding, setAdding] = useState(false);
  const items = catalog.data?.items.filter(item => item.name.toLowerCase().includes(search.trim().toLowerCase())) ?? [];
  const canManage = role === "org_admin" || role === "org_manager";
  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="maintenanceCatalog" title={copy.maintenanceCatalog} description={copy.servicesAvailableWhenSettingUpVehicleRemindersSet}
        actions={canManage && <Button onClick={() => setAdding(true)}>{copy.addCustomItem}</Button>} />
      <Card className="overflow-hidden">
        <SectionHeading title={copy.serviceItems} count={catalog.data?.items.length}>
          <div className="w-full sm:w-72"><Input label={copy.searchServices} type="search" value={search} onChange={event => setSearch(event.target.value)} /></div>
        </SectionHeading>
        {catalog.isLoading && <p className="p-5 text-sm text-ink-caption">{copy.loadingServices}</p>}
        {catalog.error && <p role="alert" className="p-5 text-sm text-danger">{copy.couldNotLoadServices}{" "}<button className="underline" onClick={() => catalog.refetch()}>{copy.retry}</button></p>}
        {!catalog.isLoading && !catalog.error && <>
          <ul className="divide-y divide-line">
            {items.map(item => <li className="flex items-center justify-between gap-4 px-5 py-4 hover:bg-skeleton/50" key={item.catalog_key}>
              <span className="font-medium">{item.name}</span>
              <span className={`shrink-0 rounded-md border px-2 py-1 text-xs ${item.source === "org" ? "border-line-strong text-ink" : "border-line text-ink-caption"}`}>{item.source === "org" ? copy.custom : copy.suggested}</span>
            </li>)}
          </ul>
          {items.length === 0 && (
            <EmptyState
              title={search.trim() ? copy.noServicesMatchYourSearch : copy.noServiceItemsYet}
              description={search.trim() ? copy.tryAnotherServiceName : canManage ? copy.addACustomItemToGetStarted : copy.servicesYourFleetTeamAddsWillAppearHere}
            />
          )}
        </>}
        <div className="border-t border-line bg-panel px-5 py-4 text-sm text-ink-caption">
          {copy.customItemsAreSharedAcrossYourFleet}{" "}<Link href="/vehicles" className="text-link underline underline-offset-4">{copy.setUpRemindersOnAVehicle}</Link>
        </div>
      </Card>
      {adding && <CreateCatalogItem orgId={orgId} onClose={() => setAdding(false)} />}
    </div>
  );
}

function CreateCatalogItem({ orgId, onClose }: { orgId: string | null; onClose: () => void }) {
  const copy = useFleetCopy("maintenanceTemplates");
  const common = useFleetCopy("common");
  const formId = useId();
  const [name, setName] = useState("");
  const [error, setError] = useFleetMessageState("maintenanceTemplates", null);
  const create = useCreateServiceCatalogItem(orgId);
  async function submit(event: React.FormEvent) {
    event.preventDefault();
    if (!name.trim()) { setError({ key: "enterAServiceName" }); return; }
    setError(null);
    try { await create.mutateAsync(name.trim()); onClose(); }
    catch (failure) { setError(failure instanceof Error ? failure.message : { key: "couldNotAddItemPleaseRetry" }); }
  }
  return <ServiceDialog title={copy.addCustomItem} description={copy.addAServiceNameForYourFleetDue}
    onClose={onClose} busy={create.isPending} footer={<>
      <Button variant="secondary" disabled={create.isPending} onClick={onClose}>{common.cancel}</Button>
      <Button type="submit" form={formId} disabled={create.isPending}>{create.isPending ? copy.adding : copy.addCustomItem}</Button>
    </>}>
    <form id={formId} onSubmit={submit} className="flex flex-col gap-4">
      <Input autoFocus label={copy.serviceName} placeholder={copy.eGHydraulicFluidChange} required maxLength={80} value={name} onChange={event => setName(event.target.value)} />
      {error && <p role="alert" className="text-sm text-danger">{error}</p>}
    </form>
  </ServiceDialog>;
}
