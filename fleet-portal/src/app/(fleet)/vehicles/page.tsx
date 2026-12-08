"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage, lookupLabel } from "@/i18n/format";
import { useMemo, useRef, useState } from "react";
import Link from "next/link";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { FleetModal } from "@/components/layout/fleet-modal";
import { SearchInput } from "@dco/ui/components/search-input";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeadCell,
  TableRow,
} from "@dco/ui/components/table";
import {
  useCreateVehicle,
  useImportJob,
  useImportVehicleCsv,
  useVehicles,
} from "@/lib/api/hooks";
import {
  type VehicleCreateInput,
} from "@/lib/api/types";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";


const emptyForm: VehicleCreateInput = {
  id: "",
  name: "",
  make: "",
  model: "",
  year: new Date().getFullYear(),
  license_plate: "",
  vin: "",
  fuel_type: "petrol",
  vehicle_class: "car",
  mileage: 0,
  lifecycle_template: "taxi_fleet",
};

function statusTone(status: string): "success" | "warning" | "danger" | "info" | "neutral" {
  if (["available", "in_service", "listed"].includes(status)) return "success";
  if (["maintenance", "inspection", "return", "reserved"].includes(status)) return "warning";
  if (["retired", "sold"].includes(status)) return "danger";
  return "info";
}

export default function VehiclesPage() {
  const copy = useFleetCopy("vehicles");
  const labels = useFleetCopy("vehicleOptions");
  const vehicleClassOptions = Object.entries(labels.classes).map(([value, label]) => ({ value, label }));
  const lifecycleTemplateOptions = Object.entries(labels.lifecycles).map(([value, label]) => ({ value, label }));
  const fuelOptions = [
    { value: "petrol", label: copy.petrol },
    { value: "electric", label: copy.electric },
    { value: "hybrid_plugin", label: copy.hybrid },
  ];
  const importInput = useRef<HTMLInputElement>(null);
  const orgId = useOrgId();
  const role = useOrgRole();
  const canManage = role === "org_admin" || role === "org_manager";
  const canImport = role === "org_admin";

  const { data, isLoading } = useVehicles(orgId);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("");
  const [lifecycleFilter, setLifecycleFilter] = useState("");
  const [classFilter, setClassFilter] = useState("");
  const [showCreate, setShowCreate] = useState(false);
  const [form, setForm] = useState<VehicleCreateInput>({ ...emptyForm, id: crypto.randomUUID() });
  const [createError, setCreateError] = useFleetMessageState("vehicles", null);
  const [importJobId, setImportJobId] = useState<string | null>(null);

  const createVehicle = useCreateVehicle(orgId);
  const importCsv = useImportVehicleCsv(orgId);
  const { data: importJob } = useImportJob(orgId, importJobId);

  const vehicles = useMemo(() => data?.items ?? [], [data]);
  const statusCounts = useMemo(() => {
    const map = new Map<string, number>();
    for (const v of vehicles) map.set(v.status, (map.get(v.status) ?? 0) + 1);
    return [...map.entries()].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]));
  }, [vehicles]);

  const filtered = vehicles.filter((v) => {
    const q = search.toLowerCase();
    const matchesSearch =
      !q ||
      v.name.toLowerCase().includes(q) ||
      v.license_plate.toLowerCase().includes(q) ||
      v.vin.toLowerCase().includes(q) ||
      `${v.make} ${v.model}`.toLowerCase().includes(q);
    const matchesStatus = !statusFilter || v.status === statusFilter;
    const matchesLifecycle = !lifecycleFilter || v.lifecycle_template === lifecycleFilter;
    const matchesClass = !classFilter || (v.vehicle_class ?? "car") === classFilter;
    return matchesSearch && matchesStatus && matchesLifecycle && matchesClass;
  });

  async function onCreate() {
    setCreateError(null);
    try {
      await createVehicle.mutateAsync(form);
      setShowCreate(false);
      setForm({ ...emptyForm, id: crypto.randomUUID() });
    } catch (error) {
      setCreateError(error instanceof Error ? error.message : { key: "failedToAddVehicle" });
    }
  }

  async function onImport(file: File) {
    try {
      const job = await importCsv.mutateAsync(file);
      setImportJobId(job.job_id);
    } catch {
      setImportJobId(null);
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="vehicles"
        title={copy.vehicleInventory}
        meta={
          filtered.length === vehicles.length
            ? formatMessage(copy.vehicles, { length: String(vehicles.length) })
            : formatMessage(copy.ofVehicles, { length: String(filtered.length), length2: String(vehicles.length) })
        }
        actions={
          <>
            {canImport ? (
              <>
                <input
                  ref={importInput}
                  type="file"
                  accept=".csv"
                  className="hidden"
                  onChange={(e) => {
                    const file = e.target.files?.[0];
                    if (file) void onImport(file);
                    e.target.value = "";
                  }}
                />
                <Button variant="secondary" onClick={() => importInput.current?.click()}>
                  {copy.importCsv}
                </Button>
              </>
            ) : null}
            {canManage ? <Button onClick={() => setShowCreate(true)}>{copy.addVehicle}</Button> : null}
          </>
        }
      />

      {importJob ? (
        <Card className="p-4 text-sm">
          <p className="text-ink">
            {copy.importJob}{" "}<span className="font-mono">{importJob.job_id}</span>{" "}
            <Badge
              tone={
                importJob.status === "completed"
                  ? "success"
                  : importJob.status === "failed"
                    ? "danger"
                    : "info"
              }
            >
              {lookupLabel(copy.importStatuses, importJob.status) ?? importJob.status}
            </Badge>
            {typeof importJob.total_rows === "number" ? formatMessage(copy.rows, { total_rows: String(importJob.total_rows) }) : ""}
          </p>
          {importJob.results?.length ? (
            <ul className="mt-2 list-inside list-disc text-ink-caption">
              {importJob.results.slice(0, 8).map((r, i) => (
                <li key={i}>{r.error ?? r.plate ?? JSON.stringify(r)}</li>
              ))}
            </ul>
          ) : null}
        </Card>
      ) : null}

      <div className="flex flex-col gap-3">
        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            onClick={() => setStatusFilter("")}
            className={`rounded-full border px-3 py-1 text-xs transition-colors ${
              statusFilter === ""
                ? "border-transparent bg-btn-primary font-semibold text-on-gold"
                : "border-line-subtle bg-card text-ink-muted hover:border-line-strong hover:text-ink"
            }`}
          >
            {copy.all}{" "}<span className="font-mono">{vehicles.length}</span>
          </button>
          {statusCounts.map(([status, count]) => (
            <button
              key={status}
              type="button"
              onClick={() => setStatusFilter(statusFilter === status ? "" : status)}
              className={`rounded-full border px-3 py-1 text-xs transition-colors ${
                statusFilter === status
                  ? "border-transparent bg-btn-primary font-semibold text-on-gold"
                  : "border-line-subtle bg-card text-ink-muted hover:border-line-strong hover:text-ink"
              }`}
            >
              {lookupLabel(labels.statuses, status) ?? status} <span className="font-mono">{count}</span>
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-end gap-3">
          <SearchInput
            value={search}
            onChange={setSearch}
            placeholder={copy.searchNamePlateVin}
            className="w-72"
          />
          <Select
            label={copy.lifecycle}
            options={lifecycleTemplateOptions}
            placeholder={copy.allLifecycles}
            value={lifecycleFilter}
            onChange={setLifecycleFilter}
            className="w-44"
          />
          <Select
            label={copy.class}
            options={vehicleClassOptions}
            placeholder={copy.allClasses}
            value={classFilter}
            onChange={setClassFilter}
            className="w-44"
          />

        </div>
      </div>

      <Card>
        {isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={6} cols={6} />
          </div>
        ) : filtered.length === 0 ? (
          <EmptyState
            title={vehicles.length === 0 ? copy.noVehiclesYet : copy.noVehiclesMatch}
            description={
              vehicles.length === 0
                ? copy.addVehiclesOneAtATimeOrImport
                : copy.adjustTheSearchOrFiltersToSeeMore
            }
            action={
              vehicles.length === 0 && canManage ? (
                <Button onClick={() => setShowCreate(true)}>{copy.addVehicle}</Button>
              ) : null
            }
          />
        ) : (
          <Table>
            <TableHead>
              <TableRow>

                <TableHeadCell>{copy.vehicle}</TableHeadCell>
                <TableHeadCell>{copy.plate}</TableHeadCell>
                <TableHeadCell>{copy.lifecycle}</TableHeadCell>
                <TableHeadCell>{copy.status}</TableHeadCell>
                <TableHeadCell>{copy.distance}</TableHeadCell>
                <TableHeadCell />
              </TableRow>
            </TableHead>
            <TableBody>
              {filtered.map((vehicle) => {
                return (
                  <TableRow key={vehicle.id}>

                    <TableCell>
                      <Link
                        href={`/vehicles/${vehicle.id}`}
                        className="font-medium text-ink hover:text-gold"
                      >
                        {vehicle.name}
                      </Link>
                      <p className="text-xs text-ink-caption">
                        {vehicle.year} {vehicle.make} {vehicle.model}
                      </p>
                    </TableCell>
                    <TableCell className="font-mono text-xs">{vehicle.license_plate}</TableCell>
                    <TableCell className="text-xs text-ink-muted">
                      {lifecycleTemplateOptions.find((o) => o.value === vehicle.lifecycle_template)
                        ?.label ?? vehicle.lifecycle_template}
                    </TableCell>
                    <TableCell>
                      <Badge tone={statusTone(vehicle.status)}>{lookupLabel(labels.statuses, vehicle.status) ?? vehicle.status}</Badge>
                    </TableCell>
                    <TableCell className="font-mono text-xs text-ink-caption">
                      {vehicle.mileage.toLocaleString(undefined, { maximumFractionDigits: 0 })}{" "}{copy.km}
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center justify-end gap-2">

                        <Link
                          href={`/vehicles/${vehicle.id}`}
                          className="font-display text-sm font-semibold text-gold hover:underline"
                        >
                          {copy.view}
                        </Link>
                      </div>
                    </TableCell>
                  </TableRow>
                );
              })}
            </TableBody>
          </Table>
        )}
      </Card>

      <FleetModal
        open={showCreate}
        onClose={() => setShowCreate(false)}
        title={copy.addVehicle}
        confirmLabel={copy.addVehicle}
        loading={createVehicle.isPending}
        onSubmit={() => void onCreate()}
      >
        <div className="flex flex-col gap-3">
          <Input
            label={copy.name}
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
          />
          <div className="grid grid-cols-2 gap-3">
            <Input
              label={copy.make}
              value={form.make}
              onChange={(e) => setForm({ ...form, make: e.target.value })}
            />
            <Input
              label={copy.model}
              value={form.model}
              onChange={(e) => setForm({ ...form, model: e.target.value })}
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <Input
              label={copy.year}
              type="number"
              value={form.year}
              onChange={(e) => setForm({ ...form, year: Number(e.target.value) })}
            />
            <Input
              label={copy.licensePlate}
              value={form.license_plate}
              onChange={(e) => setForm({ ...form, license_plate: e.target.value })}
            />
          </div>
          <Input
            label={copy.vin17Characters}
            value={form.vin}
            maxLength={17}
            onChange={(e) => setForm({ ...form, vin: e.target.value })}
          />
          <div className="grid grid-cols-2 gap-3">
            <Select
              label={copy.fuel}
              options={fuelOptions}
              value={form.fuel_type}
              onChange={(value) =>
                setForm({ ...form, fuel_type: value as VehicleCreateInput["fuel_type"] })
              }
            />
            <Select
              label={copy.class}
              options={vehicleClassOptions}
              value={form.vehicle_class ?? "car"}
              onChange={(value) =>
                setForm({ ...form, vehicle_class: value as VehicleCreateInput["vehicle_class"] })
              }
            />
          </div>
          <Select
            label={copy.lifecycle}
            options={lifecycleTemplateOptions}
            value={form.lifecycle_template}
            onChange={(value) =>
              setForm({
                ...form,
                lifecycle_template: value as VehicleCreateInput["lifecycle_template"],
              })
            }
          />
          <Input
            label={copy.odometerKm}
            type="number"
            value={form.mileage}
            onChange={(e) => setForm({ ...form, mileage: Number(e.target.value) })}
          />
          {createError ? (
            <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">
              {createError}
            </p>
          ) : null}
        </div>
      </FleetModal>
    </div>
  );
}
