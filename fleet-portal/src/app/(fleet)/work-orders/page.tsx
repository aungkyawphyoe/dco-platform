"use client";

import { Input } from "@dco/ui/components/input";
import { useFleetCurrency, type Currency } from "@/lib/api/currency";
import { Suspense, useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import Link from "next/link";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Modal } from "@dco/ui/components/modal";
import { Select } from "@dco/ui/components/select";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Skeleton } from "@dco/ui/components/skeleton";
import { WorkOrderVehicleFilter } from "@/components/vehicles/work-order-vehicle-filter";
import { vehicleServiceHref } from "@/lib/fleet-record-links";
import { useMembers, useUpdateWorkOrder, useVehicles, useWorkOrders } from "@/lib/api/hooks";
import type { WorkOrder } from "@/lib/api/types";
import { useOrgId, useOrgRole, useSession } from "@/lib/auth/session-context";
import { formatDateTime } from "@dco/ui/lib/format";

function urgencyTone(urgency: string): "danger" | "warning" | "neutral" {
  if (urgency === "critical" || urgency === "high") return "danger";
  if (urgency === "medium") return "warning";
  return "neutral";
}

function WorkOrderCard({
  order,
  vehicleName,
  action,
}: {
  order: WorkOrder;
  vehicleName: string;
  action?: React.ReactNode;
}) {
  return (
    <article className="rounded-lg border border-line-subtle bg-card p-4">
      <div className="flex items-start justify-between gap-3">
        <p className="font-medium text-ink">{vehicleName}</p>
        <Badge tone={order.status === "cancelled" ? "neutral" : urgencyTone(order.urgency)}>
          {order.status === "cancelled" ? "cancelled" : order.urgency}
        </Badge>
      </div>
      <p className="mt-2 text-sm capitalize text-ink">{order.issue_type.replaceAll("_", " ")}</p>
      <p className="mt-1 line-clamp-2 text-xs text-ink-caption">{order.description}</p>
      {order.status === "cancelled" && order.cancellation_reason ? (
        <p className="mt-2 text-xs text-ink-caption">
          Cancelled: {order.cancellation_reason}
        </p>
      ) : null}
      <p className="mt-3 font-mono text-xs text-ink-caption">
        {order.odometer_km.toLocaleString(undefined, { maximumFractionDigits: 0 })} km
      </p>
      <p className="text-xs text-ink-faint">
        {order.reported_at ? formatDateTime(order.reported_at) : "Reported"}
      </p>
      {order.completion_cost !== null && order.completion_cost !== undefined && <p className="mt-2 text-sm">Completion cost: {order.completion_cost.toLocaleString(undefined, { maximumFractionDigits: 20 })} {order.currency}</p>}
      {order.completed_service_record_id && (
        <Link href={vehicleServiceHref(order.vehicle_id, order.completed_service_record_id)} className="mt-3 inline-block text-sm text-gold underline underline-offset-2 focus-visible:outline-2 focus-visible:outline-focus">
          View service record
        </Link>
      )}
      {action ? <div className="mt-3">{action}</div> : null}
    </article>
  );
}

function PipelineColumn({
  title,
  accent,
  orders,
  emptyText,
  renderCard,
}: {
  title: string;
  accent: string;
  orders: WorkOrder[];
  emptyText: string;
  renderCard: (order: WorkOrder) => React.ReactNode;
}) {
  return (
    <section className="flex min-w-0 flex-col gap-3">
      <div
        className={`flex items-center justify-between rounded-md border-t-2 bg-panel px-4 py-2.5 ${accent}`}
      >
        <h2 className="font-display text-sm font-semibold text-ink">{title}</h2>
        <Badge tone="neutral">{orders.length}</Badge>
      </div>
      {orders.length === 0 ? (
        <Card><EmptyState title={emptyText} /></Card>
      ) : (
        orders.map((order) => <div key={order.id} id={`order-${order.id}`} className="scroll-mt-6">{renderCard(order)}</div>)
      )}
    </section>
  );
}

export default function WorkOrdersPage() {
  return (
    <Suspense fallback={<Skeleton className="h-40 w-full" />}>
      <WorkOrdersBoard />
    </Suspense>
  );
}

function WorkOrdersBoard() {
  const router = useRouter();
  const params = useSearchParams();
  const vehicleId = params.get("vehicle")?.toLowerCase() || null;
  const orgId = useOrgId();
  const role = useOrgRole();
  const { user } = useSession();
  const canManage = role === "org_admin" || role === "org_manager";

  const { data, isLoading, isError, isFetching, refetch } = useWorkOrders(orgId, vehicleId);
  const { data: members } = useMembers(orgId);
  const vehiclesQuery = useVehicles(orgId);
  const updateOrder = useUpdateWorkOrder(orgId);
  const currencyQuery = useFleetCurrency(orgId);
  const fleetCurrency = currencyQuery.data ? (currencyQuery.data.enabled ? currencyQuery.data.currency : "MMK") : null;
  const [draftCurrency, setDraftCurrency] = useState<Currency | null>(null);
  const [cost, setCost] = useState("");
  const [error, setError] = useState<string | null>(null);

  const [advance, setAdvance] = useState<{ id: string; next: string; assign?: boolean } | null>(
    null,
  );
  const [assignee, setAssignee] = useState("");
  const [notes, setNotes] = useState("");
  const [cancelling, setCancelling] = useState<WorkOrder | null>(null);
  const [cancelReason, setCancelReason] = useState("");

  useEffect(() => {
    if (window.location.hash) document.getElementById(window.location.hash.slice(1))?.scrollIntoView({ block: "center" });
  }, [data]);

  const orders = data?.items ?? [];
  const vehicles = vehiclesQuery.data?.items ?? [];
  const selectedVehicle = vehicles.find((vehicle) => vehicle.id === vehicleId);
  const currencyFor = (order?: WorkOrder) => vehicles.find(v => v.id === order?.vehicle_id)?.base_currency ?? fleetCurrency;
  const currentCurrency = currencyFor(orders.find(o => o.id === advance?.id));
  const mechanics =
    members?.items.filter((m) => ["org_manager", "org_mechanic"].includes(m.role)) ?? [];

  function nextStatus(status: string): string | null {
    if (status === "reported") return "in_progress";
    if (status === "in_progress") return "completed";
    return null;
  }

  const byStage = (stage: string) => orders.filter((o) => o.status === stage);
  const reported = byStage("reported");
  const inProgress = byStage("in_progress");
  const completed = byStage("completed");
  const cancelled = byStage("cancelled");
  const openCount = reported.length + inProgress.length;
  const criticalOpen = orders.filter(
    (o) =>
      o.status !== "completed" &&
      o.status !== "cancelled" &&
      (o.urgency === "critical" || o.urgency === "high"),
  ).length;

  const vehicleName = (id: string) => vehicles.find((v) => v.id === id)?.name ?? id.slice(0, 8);

  function selectVehicle(id: string | null) {
    if (id === vehicleId) return;
    const next = new URLSearchParams(params);
    if (id) next.set("vehicle", id);
    else next.delete("vehicle");
    router.replace(next.size ? `/work-orders?${next}` : "/work-orders", { scroll: false });
  }

  async function onAdvance() {
    if (!advance) return;
    setError(null);
    if (advance.next === "completed") {
      if (!draftCurrency || currencyQuery.isError || draftCurrency !== currentCurrency) {
        setError("Fleet currency is unavailable or has changed. Confirm the current currency and re-enter the cost.");
        return;
      }
      const pattern = draftCurrency === "MMK" ? /^\d+$/ : /^\d+(?:\.\d{1,2})?$/;
      if (!pattern.test(cost) || !Number.isFinite(Number(cost))) {
        setError(draftCurrency === "MMK" ? "Enter a non-negative whole MMK amount." : "Enter a non-negative amount with at most two decimal places.");
        return;
      }
    }
    try {
      await updateOrder.mutateAsync({
        id: advance.id,
        status: advance.next,
        ...(advance.assign && assignee ? { assigned_to: assignee } : {}),
        ...(advance.next === "completed" ? { completion_cost: Number(cost), currency: draftCurrency!, resolution_notes: notes || null } : {}),
      });
      setAdvance(null);
      setAssignee("");
      setNotes("");
      setCost("");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Unable to update work order.");
      await currencyQuery.refetch();
    }
  }

  async function onCancelWorkOrder() {
    if (!cancelling) return;
    setError(null);
    if (!cancelReason.trim()) {
      setError("Record why this repair is being cancelled.");
      return;
    }
    try {
      await updateOrder.mutateAsync({
        id: cancelling.id,
        status: "cancelled",
        cancellation_reason: cancelReason.trim(),
      });
      setCancelling(null);
      setCancelReason("");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Unable to cancel work order.");
    }
  }

  function actionFor(order: WorkOrder) {
    const next = nextStatus(order.status);
    if (!canManage || !next) return undefined;
    return (
      <div className="flex flex-col gap-2">
        <Button
          size="sm"
          variant={next === "in_progress" ? "primary" : "secondary"}
          className="w-full"
          onClick={() => {
            setCost(""); setNotes(""); setAssignee(""); setError(null); setDraftCurrency(currencyFor(order));
            setAdvance({ id: order.id, next, assign: next === "in_progress" });
          }}
        >
          {next === "in_progress" ? "Start work" : "Mark completed"}
        </Button>
        <Button
          size="sm"
          variant="destructive"
          className="w-full"
          onClick={() => {
            setCancelReason("");
            setError(null);
            setCancelling(order);
          }}
        >
          Cancel repair
        </Button>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="workOrders"
        title="Work Orders"
        meta={
          orders.length === 0
            ? undefined
            : `${openCount} open, ${criticalOpen} critical or high`
        }
        actions={
          <WorkOrderVehicleFilter
            vehicles={vehicles}
            selectedId={vehicleId}
            loading={vehiclesQuery.isLoading}
            failed={vehiclesQuery.isError}
            onSelect={selectVehicle}
          />
        }
      />

      {isError ? (
        <Card>
          <EmptyState
            title="Could not load work orders"
            action={<Button variant="secondary" onClick={() => void refetch()} disabled={isFetching}>Try again</Button>}
          />
        </Card>
      ) : isLoading ? (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2 xl:grid-cols-4">
          {[0, 1, 2, 3].map((i) => (
            <Skeleton key={i} className="h-40 w-full" />
          ))}
        </div>
      ) : orders.length === 0 && !vehicleId ? (
        <Card>
          <EmptyState
            title="No work orders"
            description="Drivers report issues from their assignment; orders appear here."
          />
        </Card>
      ) : (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2 xl:grid-cols-4">
          {orders.length === 0 && (
            <p className="col-span-full text-sm text-ink-caption" role="status">
              No work orders for {selectedVehicle?.name ?? "the selected vehicle"}.
            </p>
          )}
          <PipelineColumn
            title="Reported"
            accent="border-t-warning"
            orders={reported}
            emptyText="No reported work orders"
            renderCard={(order) => (
              <WorkOrderCard
                order={order}
                vehicleName={vehicleName(order.vehicle_id)}
                action={actionFor(order)}
              />
            )}
          />
          <PipelineColumn
            title="In progress"
            accent="border-t-info"
            orders={inProgress}
            emptyText="No active repairs"
            renderCard={(order) => (
              <WorkOrderCard
                order={order}
                vehicleName={vehicleName(order.vehicle_id)}
                action={actionFor(order)}
              />
            )}
          />
          <PipelineColumn
            title="Completed"
            accent="border-t-success"
            orders={completed}
            emptyText="No completed work orders"
            renderCard={(order) => (
              <WorkOrderCard order={order} vehicleName={vehicleName(order.vehicle_id)} />
            )}
          />
          <PipelineColumn
            title="Cancelled"
            accent="border-t-line-strong"
            orders={cancelled}
            emptyText="No cancelled work orders"
            renderCard={(order) => (
              <WorkOrderCard order={order} vehicleName={vehicleName(order.vehicle_id)} />
            )}
          />
        </div>
      )}

      <Modal
        open={Boolean(advance)}
        onClose={() => setAdvance(null)}
        title={advance?.next === "completed" ? "Complete work order" : "Start work order"}
        confirmLabel={advance?.next === "completed" ? "Complete" : "Start"}
        loading={updateOrder.isPending}
        onSubmit={() => void onAdvance()}
      >
        <div className="flex flex-col gap-3">
          {advance?.assign ? (
            <Select
              label="Assign to"
              options={[
                { value: "", label: "Unassigned" },
                ...mechanics.map((m) => ({
                  value: m.user_id,
                  label: m.display_name || m.email,
                })),
              ]}
              value={assignee}
              onChange={setAssignee}
            />
          ) : null}
          {advance?.next === "completed" ? (
            <>
            <Input label={`Completion cost (${draftCurrency ?? "currency not selected"})`} inputMode="decimal" value={cost} onChange={e => setCost(e.target.value)} />
            <p className="text-xs">Enter the equivalent cost in {draftCurrency ?? "the fleet currency"}. No automatic conversion is applied. You may record the original amount in notes.</p>
            {currentCurrency && currentCurrency !== draftCurrency && <Button variant="secondary" onClick={() => { setDraftCurrency(currentCurrency); setCost(""); setError(null); }}>Use {currentCurrency} and re-enter cost</Button>}
            <textarea
              className="min-h-20 rounded-md border border-line-strong bg-field p-3 text-sm text-ink"
              placeholder="Resolution notes (optional)"
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
            />
            </>
          ) : null}
          {error && <p role="alert" className="text-danger">{error}</p>}
          <p className="text-xs text-ink-caption">
            Signed in as {user?.email} ({role ?? "—"})
          </p>
        </div>
      </Modal>

      <Modal
        open={Boolean(cancelling)}
        onClose={() => {
          if (!updateOrder.isPending) {
            setCancelling(null);
            setCancelReason("");
            setError(null);
          }
        }}
        title="Cancel repair"
        confirmLabel="Cancel repair"
        destructive
        loading={updateOrder.isPending}
        onSubmit={() => void onCancelWorkOrder()}
      >
        <div className="flex flex-col gap-3">
          <p>
            This clears the open repair so handover can proceed. The reason is
            retained in the work-order audit.
          </p>
          <label className="flex flex-col gap-1.5 text-xs font-medium text-ink-caption">
            Reason
            <textarea
              className="min-h-24 rounded-md border border-line-strong bg-field p-3 text-sm text-ink"
              rows={3}
              maxLength={1000}
              value={cancelReason}
              onChange={(event) => {
                setCancelReason(event.target.value);
                setError(null);
              }}
            />
          </label>
          {error && <p role="alert" className="text-danger">{error}</p>}
        </div>
      </Modal>
    </div>
  );
}
