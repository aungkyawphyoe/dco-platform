"use client";

import { useState, type FormEvent } from "react";
import { useQuery } from "@tanstack/react-query";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeadCell, TableRow } from "@dco/ui/components/table";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { apiGet } from "@/lib/api/client";
import { useMembers, useVehicles } from "@/lib/api/hooks";
import type { paths } from "@/lib/api/schema";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

type TripList = paths["/organizations/{id}/trips"]["get"]["responses"][200]["content"]["application/json"];
const purposeLabels: Record<string, string> = {
  delivery: "Delivery", client_visit: "Client visit", inter_branch: "Inter-branch", other: "Other",
};
const decimal = new Intl.NumberFormat(undefined, { maximumFractionDigits: 1 });

export default function TripsPage() {
  const org = useOrgId();
  const role = useOrgRole();
  if (!org || (role !== "org_admin" && role !== "org_manager")) {
    return <FleetGuideHeader guide="trips" title="Trips" description="Fleet Admin or Manager access is required." />;
  }
  return <TripLedger key={org} org={org} />;
}

function TripLedger({ org }: { org: string }) {
  const [filters, setFilters] = useState("");
  const [choices, setChoices] = useState({ vehicle_id: "", driver_id: "", purpose: "", billable: "" });
  function changeChoice(key: keyof typeof choices, value: string) {
    setChoices(current => ({ ...current, [key]: value }));
  }
  const [page, setPage] = useState(1);
  const vehicles = useVehicles(org);
  const members = useMembers(org);
  const list = useQuery({
    queryKey: ["fleet", "trips", org, filters, page],
    queryFn: () => apiGet<TripList>(`/organizations/${org}/trips?page=${page}&${filters}`),
  });
  const formatDate = new Intl.DateTimeFormat(undefined, {
    dateStyle: "medium", timeStyle: "short", timeZone: list.data?.timezone ?? "UTC",
  });

  function filter(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const query = new URLSearchParams();
    new FormData(event.currentTarget).forEach((value, key) => {
      if (typeof value === "string" && value) query.set(key, value);
    });
    for (const [key, value] of Object.entries(choices)) if (value) query.set(key, value);
    setFilters(query.toString());
    setPage(1);
  }

  return (
    <div className="flex flex-col gap-5">
      <FleetGuideHeader guide="trips" title="Trips" description="Review completed trips and the odometer readings drivers recorded." />
      <Card className="p-4">
        <form onSubmit={filter} className="grid grid-cols-1 items-end gap-3 sm:grid-cols-2 xl:grid-cols-4">
          <Select label="Vehicle" value={choices.vehicle_id} onChange={value => changeChoice("vehicle_id", value)} options={[{ value: "", label: "All vehicles" },
            ...(vehicles.data?.items ?? []).map(vehicle => ({ value: vehicle.id, label: vehicle.name }))]} />
          <Select label="Driver" value={choices.driver_id} onChange={value => changeChoice("driver_id", value)} options={[{ value: "", label: "All drivers" },
            ...(members.data?.items ?? []).filter(member => member.role === "org_driver")
              .map(member => ({ value: member.user_id, label: member.display_name || member.email || "Driver" }))]} />
          <Select label="Purpose" value={choices.purpose} onChange={value => changeChoice("purpose", value)} options={[{ value: "", label: "All purposes" },
            ...Object.entries(purposeLabels).map(([value, label]) => ({ value, label }))]} />
          <Select label="Billable status" value={choices.billable} onChange={value => changeChoice("billable", value)} options={[
            { value: "", label: "Any status" }, { value: "true", label: "Billable" },
            { value: "false", label: "Non-billable" }, { value: "unset", label: "Unspecified" },
          ]} />
          <Input label="From" name="from" type="date" />
          <Input label="Before" name="before" type="date" />
          <Button type="submit">Apply filters</Button>
        </form>
      </Card>
      <Card>
        {list.isPending ? <div className="p-4" role="status" aria-label="Loading trips"><SkeletonTable rows={4} cols={5} /></div>
          : list.isError ? <div className="flex flex-wrap items-center gap-3 p-4" role="alert">
            <p>Could not load trips.</p><Button variant="secondary" onClick={() => void list.refetch()}>Retry</Button>
          </div>
          : list.data.items.length === 0 ? <EmptyState title="No completed trips"
            description={filters ? "Change the filters to see other trips." : "Trips appear after drivers end them and their phones sync."} />
          : <>
            <div className="overflow-x-auto">
              <Table>
                <TableHead>
                  <TableRow>
                    <TableHeadCell>Destination</TableHeadCell>
                    <TableHeadCell>Vehicle and driver</TableHeadCell>
                    <TableHeadCell>Started</TableHeadCell>
                    <TableHeadCell>Purpose</TableHeadCell>
                    <TableHeadCell>Distance</TableHeadCell>
                  </TableRow>
                </TableHead>
                <TableBody>
                  {list.data.items.map(trip => (
                    <TableRow key={trip.id}>
                      <TableCell className="min-w-48 font-medium">{trip.destination}</TableCell>
                      <TableCell>{trip.vehicle_name ?? "Transferred vehicle"}
                        <div className="text-sm text-ink-caption">{trip.driver_name ?? "Driver"}</div>
                      </TableCell>
                      <TableCell>{formatDate.format(new Date(trip.started_at))}</TableCell>
                      <TableCell>
                        <div className="mb-1">{purposeLabels[trip.purpose] ?? trip.purpose}</div>
                        {trip.billable != null && <Badge tone="neutral">{trip.billable ? "Billable" : "Non-billable"}</Badge>}
                      </TableCell>
                      <TableCell className="min-w-36 tabular-nums">
                        <div className="font-semibold">{decimal.format(trip.end_odometer - trip.start_odometer)} {trip.odometer_unit}</div>
                        <div className="text-sm text-ink-caption">
                          {decimal.format(trip.start_odometer)} to {decimal.format(trip.end_odometer)}
                        </div>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
            <div className="flex flex-wrap items-center justify-between gap-2 p-4 text-sm">
              <span>Page {page} · {list.data.timezone}</span>
              <div className="flex gap-2">
                <Button variant="secondary" disabled={page === 1} onClick={() => setPage(page - 1)}>Previous</Button>
                <Button variant="secondary" disabled={!list.data.has_more} onClick={() => setPage(page + 1)}>Next</Button>
              </div>
            </div>
          </>}
      </Card>
    </div>
  );
}
