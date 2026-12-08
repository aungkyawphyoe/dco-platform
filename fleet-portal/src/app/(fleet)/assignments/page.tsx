"use client";

import { formatMessage } from "@/i18n/format";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Select } from "@dco/ui/components/select";
import { FleetModal } from "@/components/layout/fleet-modal";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { SectionHeading } from "@dco/ui/components/section-heading";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeadCell,
  TableRow,
} from "@dco/ui/components/table";
import {
  useAssignments,
  useCreateAssignment,
  useMembers,
  useRemoveAssignment,
  useVehicles,
} from "@/lib/api/hooks";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import { formatDate } from "@dco/ui/lib/format";

export default function AssignmentsPage() {
  const copy = useFleetCopy("assignments");
  const orgId = useOrgId();
  const role = useOrgRole();
  const canManage = role === "org_admin" || role === "org_manager";

  const { data: assignments, isLoading } = useAssignments(orgId);
  const { data: members } = useMembers(orgId);
  const { data: vehicles } = useVehicles(orgId);
  const createAssignment = useCreateAssignment(orgId);
  const removeAssignment = useRemoveAssignment(orgId);

  const [showAssign, setShowAssign] = useState(false);
  const [vehicleId, setVehicleId] = useState("");
  const [driverId, setDriverId] = useState("");
  const [error, setError] = useFleetMessageState("assignments", null);

  const drivers = members?.items.filter((m) => m.role === "org_driver") ?? [];
  const vehicleList = vehicles?.items ?? [];
  const memberById = new Map(members?.items.map((m) => [m.user_id, m]) ?? []);
  const vehicleById = new Map(vehicleList.map((v) => [v.id, v]));

  const active = (assignments?.items ?? []).filter((a) => a.status === "active");
  const history = (assignments?.items ?? []).filter((a) => a.status !== "active");

  async function onAssign() {
    setError(null);
    if (!vehicleId || !driverId) {
      setError({ key: "selectAVehicleAndADriver" });
      return;
    }
    try {
      await createAssignment.mutateAsync({ vehicle_id: vehicleId, driver_id: driverId });
      setShowAssign(false);
      setVehicleId("");
      setDriverId("");
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "assignmentFailed" });
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="assignments"
        title={copy.driverAssignment}
        meta={active.length ? formatMessage(copy.active, { length: String(active.length) }) : undefined}
        description={copy.assignMultipleVehiclesToEachDriverOrShare}
        actions={canManage ? <Button onClick={() => setShowAssign(true)}>{copy.assignDriver}</Button> : null}
      />

      <Card>
        <SectionHeading title={copy.activeAssignments} count={active.length} />
        {isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={4} cols={5} />
          </div>
        ) : active.length === 0 ? (
          <EmptyState
            title={copy.noActiveAssignments}
            description={copy.assignDriversToVehiclesToEnableInspectionsAnd}
          />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>{copy.vehicle}</TableHeadCell>
                <TableHeadCell>{copy.driver}</TableHeadCell>
                <TableHeadCell>{copy.assigned}</TableHeadCell>
                <TableHeadCell>{copy.status}</TableHeadCell>
                <TableHeadCell />
              </TableRow>
            </TableHead>
            <TableBody>
              {active.map((assignment) => {
                const driver = memberById.get(assignment.driver_id);
                const vehicle = vehicleById.get(assignment.vehicle_id);
                return (
                  <TableRow key={assignment.id}>
                    <TableCell>
                      <p className="text-ink">{vehicle?.name ?? copy.unknownVehicle}</p>
                      <p className="font-mono text-xs text-ink-caption">
                        {vehicle?.license_plate ?? assignment.vehicle_id.slice(0, 8)}
                      </p>
                    </TableCell>
                    <TableCell>
                      <p className="text-ink">
                        {driver?.display_name || driver?.email || assignment.driver_id.slice(0, 8)}
                      </p>
                      <p className="text-xs text-ink-caption">{driver?.email}</p>
                    </TableCell>
                    <TableCell className="font-mono text-xs text-ink-caption">
                      {assignment.assigned_at ? formatDate(assignment.assigned_at) : "—"}
                    </TableCell>
                    <TableCell>
                      <Badge tone="success">{assignment.status}</Badge>
                    </TableCell>
                    <TableCell className="text-right">
                      {canManage ? (
                        <Button
                          size="sm"
                          variant="destructive"
                          onClick={() => void removeAssignment.mutateAsync(assignment.id)}
                          disabled={removeAssignment.isPending}
                        >
                          {copy.unassign}
                        </Button>
                      ) : null}
                    </TableCell>
                  </TableRow>
                );
              })}
            </TableBody>
          </Table>
        )}
      </Card>

      {history.length ? (
        <Card>
          <SectionHeading title={copy.history} count={history.length} />
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>{copy.vehicle}</TableHeadCell>
                <TableHeadCell>{copy.driver}</TableHeadCell>
                <TableHeadCell>{copy.ended}</TableHeadCell>
                <TableHeadCell>{copy.status}</TableHeadCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {history.map((assignment) => (
                <TableRow key={assignment.id}>
                  <TableCell>
                    {vehicleById.get(assignment.vehicle_id)?.name ??
                      assignment.vehicle_id.slice(0, 8)}
                  </TableCell>
                  <TableCell className="text-ink-muted">
                    {memberById.get(assignment.driver_id)?.email ??
                      assignment.driver_id.slice(0, 8)}
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {assignment.unassigned_at ? formatDate(assignment.unassigned_at) : "—"}
                  </TableCell>
                  <TableCell>
                    <Badge tone="neutral">{assignment.status}</Badge>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </Card>
      ) : null}

      <FleetModal
        open={showAssign}
        onClose={() => setShowAssign(false)}
        title={copy.assignDriver}
        confirmLabel={copy.assign}
        loading={createAssignment.isPending}
        onSubmit={() => void onAssign()}
      >
        <div className="flex flex-col gap-3">
          <Select
            label={copy.vehicle}
            options={vehicleList.map((v) => ({
              value: v.id,
              label: `${v.name} (${v.license_plate})`,
            }))}
            placeholder={copy.selectVehicle}
            value={vehicleId}
            onChange={setVehicleId}
          />
          <Select
            label={copy.driver}
            options={drivers.map((d) => ({
              value: d.user_id,
              label: d.display_name || d.email,
            }))}
            placeholder={copy.selectDriver}
            value={driverId}
            onChange={setDriverId}
          />
          {error ? (
            <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
          ) : null}
        </div>
      </FleetModal>
    </div>
  );
}
