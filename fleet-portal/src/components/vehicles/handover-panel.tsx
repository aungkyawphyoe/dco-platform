"use client";

import type { Dictionary } from "@/i18n/types";
import { useFleetMessageState, type Message } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import { useQueryClient } from "@tanstack/react-query";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { FleetModal } from "@/components/layout/fleet-modal";
import { Select } from "@dco/ui/components/select";
import { Skeleton } from "@dco/ui/components/skeleton";
import { ApiError } from "@/lib/api/client";
import {
  useCancelHandover,
  useCompleteHandover,
  useCreateHandover,
  useHandover,
  useLookupHandoverBuyer,
  useMembers,
  useReviewHandover,
  useUpdateHandover,
  useVehicleHandovers,
  useWarrantyTemplates,
} from "@/lib/api/hooks";
import type {
  FleetVehicle,
  HandoverBuyer,
  HandoverCompletion,
  HandoverDraftInput,
  HandoverPlanItem,
  HandoverWarrantyChoice,
  VehicleHandover,
  VehicleHandoverDetail,
  VehiclePlanItem,
} from "@/lib/api/types";
import { useOrgRole, useSession } from "@/lib/auth/session-context";
import { formatDate, formatDateTime } from "@dco/ui/lib/format";
import {
  HandoverPlanEditor,
  planIssues,
  planItemsFromRows,
  planRowsFromItems,
  planSaveIssues,
  type PlanDraftRow,
} from "./handover-plan-editor";
import { QrScanner } from "./qr-scanner";

// The handover API validates sale dates against the UTC calendar day.
function serverToday(): string {
  return new Date().toISOString().slice(0, 10);
}

function seedPlan(items: VehiclePlanItem[]): HandoverPlanItem[] {
  return items.filter((item) => item.enabled).map((item) => ({
    name: item.name,
    interval_days: item.interval_days ?? null,
    time_count: item.time_count ?? null,
    time_unit: item.time_unit ?? null,
    warning_days: item.warning_days ?? null,
    warning_distance: item.warning_distance ?? null,
    interval_distance: item.interval_distance ?? null,
    next_due_on: item.next_due_on ?? null,
    next_due_mileage: item.next_due_mileage ?? null,
    initial_service_required: item.initial_service_required ?? false,
    notes: item.notes ?? null,
  }));
}

function handoverError(cause: unknown): string | Message<keyof Dictionary["handoverPanel"]> {
  if (cause instanceof ApiError) {
    switch (cause.code) {
      case "handover_changed":
        return { key: "thisHandoverChangedSinceItWasLoadedRefresh" };
      case "review_required":
        return { key: "reviewTheCurrentRevisionBeforeCompletingTheHandover" };
      case "transfer_permission_required":
        return { key: "anOrganizationAdminMustGrantYouHandoverCompletion" };
      case "handover_not_ready":
        return { key: "resolveTheBlockingIssuesBeforeContinuing" };
      case "handover_pending":
        return { key: "thisVehicleAlreadyHasAPendingHandoverDraft" };
      case "handover_not_draft":
        return { key: "thisHandoverCanNoLongerBeChanged" };
      case "buyer_not_eligible":
        return { key: "theBuyerMustBeAnExistingActivePersonal" };
      case "buyer_is_owner":
        return { key: "thisAccountAlreadyOwnsTheVehicle" };
      case "buyer_not_found":
        return { key: "noAccountMatchesThatExactEmailOrAccount" };
      case "vehicle_not_ready_for_handover":
        return { key: "theVehicleMustBeReservedInTheShowroom" };
      case "warranty_template_required":
        return { key: "selectAWarrantyTemplateOrChooseNoWarranty" };
      case "warranty_terms_missing":
        return { key: "theReviewedWarrantyTermsAreMissingChooseThe" };
      case "cancellation_reason_required":
        return { key: "recordWhyThisHandoverWasCancelled" };
      default:
        return cause.message;
    }
  }
  return cause instanceof Error
    ? cause.message
    : { key: "theHandoverRequestFailedPleaseRetry" };
}

type DraftSignature = {
  saleDate: string;
  mileage: string;
  rows: PlanDraftRow[];
  warrantyChoice: HandoverWarrantyChoice;
  warrantyTemplateId: string;
};

function draftSignature({
  saleDate,
  mileage,
  rows,
  warrantyChoice,
  warrantyTemplateId,
}: DraftSignature): string {
  const mileageNumber = mileage.trim() ? Math.floor(Number(mileage)) : null;
  return JSON.stringify({
    sale_date: saleDate || null,
    current_mileage_km: Number.isFinite(mileageNumber) ? mileageNumber : null,
    plan: rows.map((row) => {
      const timeCount = row.time_count.trim() ? Number(row.time_count) : null;
      const intervalDistance = row.interval_distance.trim()
        ? Number(row.interval_distance)
        : null;
      const nextDueMileage = row.next_due_mileage.trim()
        ? Number(row.next_due_mileage)
        : null;
      return {
        name: row.name.trim(),
        next_due_on: row.next_due_on || null,
        next_due_mileage: Number.isFinite(nextDueMileage) ? nextDueMileage : null,
        initial_service_required: row.initial_service_required,
        time_count: Number.isFinite(timeCount) ? timeCount : null,
        time_unit:
          timeCount != null && Number.isFinite(timeCount) ? row.time_unit : null,
        interval_distance: Number.isFinite(intervalDistance)
          ? intervalDistance
          : null,
        warning_days: row.warning_days,
        warning_distance: row.warning_distance,
        notes: row.notes.trim() || null,
      };
    }),
    warranty_choice: warrantyChoice,
    warranty_template_id:
      warrantyChoice === "template" ? warrantyTemplateId || null : null,
  });
}

function draftPayload(
  saleDate: string,
  mileage: string,
  rows: PlanDraftRow[],
  warrantyChoice: HandoverWarrantyChoice,
  warrantyTemplateId: string,
): HandoverDraftInput {
  const mileageNumber = mileage.trim() ? Math.floor(Number(mileage)) : null;
  return {
    sale_date: saleDate || null,
    current_mileage_km: Number.isFinite(mileageNumber) ? mileageNumber : null,
    plan: planItemsFromRows(rows),
    warranty_choice: warrantyChoice,
    warranty_template_id:
      warrantyChoice === "template" ? warrantyTemplateId || null : null,
  };
}

function buyerLabel(buyer: HandoverBuyer | null | undefined, fallback: string): string {
  return buyer?.display_name?.trim() || fallback;
}

function PlanSummary({ plan }: { plan: HandoverPlanItem[] }) {
  const copy = useFleetCopy("handoverPanel");
  if (plan.length === 0) {
    return <p className="text-sm text-ink-caption">{copy.noPlanItems}</p>;
  }
  return (
    <ul className="divide-y divide-line-subtle rounded-md border border-line-subtle">
      {plan.map((item, index) => {
        const due = [
          item.next_due_on ? formatMessage(copy.due, { date: String(formatDate(item.next_due_on)) }) : null,
          item.next_due_mileage != null
            ? formatMessage(copy.atKm, { value: String(item.next_due_mileage.toLocaleString(undefined, { maximumFractionDigits: 0 })) })
            : null,
        ]
          .filter(Boolean)
          .join(" ");
        const repeat = [
          item.time_count
            ? formatMessage(copy.every, { time_count: String(item.time_count), value2: copy[item.time_unit ?? "days"] })
            : null,
          item.interval_distance
            ? formatMessage(copy.everyKm, { value: String(item.interval_distance.toLocaleString()) })
            : null,
        ]
          .filter(Boolean)
          .join(copy.intervalJoin);
        return (
          <li
            key={`${item.name}-${index}`}
            className="flex flex-wrap items-start justify-between gap-2 px-3 py-2 text-sm"
          >
            <div>
              <p className="font-medium text-ink">{item.name}</p>
              <p className="text-xs text-ink-caption">
                {item.initial_service_required
                  ? copy.initialServiceRequiredBaselineUnknown
                  : due || copy.noDueTarget}
                {repeat ? ` \u00b7 ${repeat}` : ""}
              </p>
            </div>
          </li>
        );
      })}
    </ul>
  );
}

function BuyerIdentity({ buyer }: { buyer: HandoverBuyer }) {
  const copy = useFleetCopy("handoverPanel");
  return (
    <div className="rounded-md border border-line-subtle bg-card p-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <p className="font-medium text-ink">{buyerLabel(buyer, copy.matchedAccount)}</p>
        <Badge tone={buyer.eligible ? "success" : "danger"}>
          {buyer.eligible ? copy.eligibleBuyer : copy.notEligible}
        </Badge>
      </div>
      <p className="mt-1 text-sm text-ink-caption">
        {buyer.email_masked ?? copy.emailUnavailable}
        {buyer.phone_masked ? ` \u00b7 ${buyer.phone_masked}` : ""}
      </p>
      <p className="mt-1 font-mono text-xs text-ink-faint">{buyer.user_id}</p>
      {!buyer.eligible ? (
        <p role="alert" className="mt-2 text-sm text-danger">
          {buyer.reason ?? copy.thisAccountCannotReceiveAPersonalHandover}
        </p>
      ) : null}
    </div>
  );
}

function HandoverHeader({
  status,
  revision,
}: {
  status: VehicleHandover["status"] | null;
  revision?: number;
}) {
  const copy = useFleetCopy("handoverPanel");
  const tone =
    status === "completed"
      ? "success"
      : status === "draft"
        ? "warning"
        : "neutral";
  const label =
    status === "completed"
      ? copy.completed
      : status === "draft"
        ? (revision ? formatMessage(copy.draftRevision, { revision }) : copy.draft)
        : status === "cancelled"
          ? copy.cancelled
          : copy.notStarted;
  return <Badge tone={tone}>{label}</Badge>;
}

// \u2500\u2500\u2500 Starting a handover \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

function StartHandover({
  orgId,
  vehicle,
  planItems,
}: {
  orgId: string | null;
  vehicle: FleetVehicle;
  planItems: VehiclePlanItem[];
}) {
  const copy = useFleetCopy("handoverPanel");
  const [mode, setMode] = useState<"email" | "account" | "qr">("email");
  const [value, setValue] = useState("");
  const [buyer, setBuyer] = useState<HandoverBuyer | null>(null);
  const [error, setError] = useFleetMessageState("handoverPanel", null);
  const [qrOpen, setQrOpen] = useState(false);
  const lookup = useLookupHandoverBuyer(orgId);
  const create = useCreateHandover(orgId);
  const queryClient = useQueryClient();

  const busy = lookup.isPending || create.isPending;

  async function findBuyer() {
    setError(null);
    setBuyer(null);
    const trimmed = value.trim();
    if (!trimmed) {
      setError(
        mode === "email"
          ? { key: "enterTheBuyerSExactEmail" }
          : { key: "enterTheAccountId" },
      );
      return;
    }
    const apiMode = mode === "qr" ? "account" : mode;
    try {
      const found = await lookup.mutateAsync({ mode: apiMode, value: trimmed });
      setBuyer(found);
    } catch (cause) {
      setError(handoverError(cause));
    }
  }

  function handleQrScan(code: string) {
    setValue(code);
    setQrOpen(false);
    setMode("account");
    void findBuyer();
  }

  function closeQr() {
    setQrOpen(false);
    setMode("account");
  }

  async function start() {
    if (!buyer?.eligible || busy) return;
    setError(null);
    try {
      await create.mutateAsync({
        vehicle_id: vehicle.id,
        buyer_user_id: buyer.user_id,
        sale_date: serverToday(),
        current_mileage_km: Math.floor(vehicle.mileage),
        plan: seedPlan(planItems),
        warranty_choice: "undecided",
        warranty_template_id: null,
      });
    } catch (cause) {
      setError(handoverError(cause));
      if (cause instanceof ApiError && cause.code === "handover_pending") {
        await queryClient.invalidateQueries({
          queryKey: ["fleet", "handovers", orgId, vehicle.id],
        });
      }
    }
  }

  if (qrOpen) {
    return (
      <div className="flex flex-col gap-4">
        <p className="max-w-2xl text-sm text-ink-caption">
          {copy.pointTheCameraAtTheBuyerSAccount}
        </p>
        <QrScanner onScan={handleQrScan} onCancel={closeQr} />
        <Button
          type="button"
          variant="secondary"
          onClick={closeQr}
          disabled={busy}
        >
          {copy.enterAccountIdManuallyInstead}
        </Button>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-4">
      <p className="max-w-2xl text-sm text-ink-caption">
        {copy.identifyAnExistingActivePersonalAccountByExact}
      </p>

      <div className="grid gap-3 sm:grid-cols-[9rem_1fr_auto_auto] sm:items-end">
        <Select
          label={copy.lookupBy}
          value={mode}
          options={[
            { value: "email", label: copy.exactEmail },
            { value: "account", label: copy.accountId },
            { value: "qr", label: copy.scanQr },
          ]}
          onChange={(next) => {
            const m = next as "email" | "account" | "qr";
            setMode(m);
            if (m === "qr") {
              setQrOpen(true);
            }
            setValue("");
            setBuyer(null);
            setError(null);
          }}
          disabled={busy}
        />
        <Input
          label={mode === "email" ? copy.buyerEmail : copy.accountId}
          type={mode === "email" ? "email" : "text"}
          value={value}
          autoComplete="off"
          spellCheck={false}
          placeholder={
            mode === "email"
              ? "buyer@example.com"
              : copy.accountUuidFromTheBuyerSQrAccount
          }
          onChange={(event) => {
            setValue(event.target.value);
            setBuyer(null);
            setError(null);
          }}
          onKeyDown={(event) => {
            if (event.key === "Enter") {
              event.preventDefault();
              void findBuyer();
            }
          }}
          disabled={busy || mode === "qr"}
        />
        <Button
          type="button"
          variant="secondary"
          onClick={() => void findBuyer()}
          disabled={busy || mode === "qr"}
        >
          {lookup.isPending ? copy.lookingUp : copy.findBuyer}
        </Button>
      </div>

      {error ? (
        <p role="alert" className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">
          {error}
        </p>
      ) : null}

      {buyer ? <BuyerIdentity buyer={buyer} /> : null}

      <div className="flex flex-wrap items-center gap-3">
        <Button
          type="button"
          onClick={() => void start()}
          disabled={!buyer?.eligible || busy}
        >
          {create.isPending ? copy.startingDraft : copy.startHandoverDraft}
        </Button>
        <p className="text-xs text-ink-caption">
          {copy.theVehicleStaysReservedAndOwnedByThe}
        </p>
      </div>
    </div>
  );
}

// \u2500\u2500\u2500 Draft preparation, review, and completion \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

function HandoverDraft({
  orgId,
  vehicle,
  handover,
  canComplete,
  onCompleted,
}: {
  orgId: string | null;
  vehicle: FleetVehicle;
  handover: VehicleHandoverDetail;
  canComplete: boolean;
  onCompleted: (receipt: HandoverCompletion) => void;
}) {
  const copy = useFleetCopy("handoverPanel");
  const planCopy = useFleetCopy("handoverPlanEditor");
  const queryClient = useQueryClient();
  const update = useUpdateHandover(orgId);
  const review = useReviewHandover(orgId);
  const complete = useCompleteHandover(orgId);
  const cancel = useCancelHandover(orgId);
  const templates = useWarrantyTemplates(orgId);

  const [rows, setRows] = useState<PlanDraftRow[]>(() =>
    planRowsFromItems(handover.plan),
  );
  const [saleDate, setSaleDate] = useState(handover.sale_date ?? "");
  const [mileage, setMileage] = useState(
    handover.current_mileage_km == null
      ? ""
      : String(handover.current_mileage_km),
  );
  const [warrantyChoice, setWarrantyChoice] = useState<HandoverWarrantyChoice>(
    handover.warranty_choice,
  );
  const [warrantyTemplateId, setWarrantyTemplateId] = useState(
    handover.warranty_template_id ?? "",
  );
  const [acknowledged, setAcknowledged] = useState(false);
  const [notice, setNotice] = useFleetMessageState("handoverPanel", null);
  const [error, setError] = useFleetMessageState("handoverPanel", null);
  const [cancelOpen, setCancelOpen] = useState(false);
  const [cancelReason, setCancelReason] = useState("");
  const [cancelError, setCancelError] = useFleetMessageState("handoverPanel", null);

  const revisionRef = useRef(`${handover.id}:${handover.revision}`);
  useEffect(() => {
    const revisionKey = `${handover.id}:${handover.revision}`;
    if (revisionRef.current === revisionKey) return;
    revisionRef.current = revisionKey;
    setRows(planRowsFromItems(handover.plan));
    setSaleDate(handover.sale_date ?? "");
    setMileage(
      handover.current_mileage_km == null
        ? ""
        : String(handover.current_mileage_km),
    );
    setWarrantyChoice(handover.warranty_choice);
    setWarrantyTemplateId(handover.warranty_template_id ?? "");
    setAcknowledged(false);
    setError(null);
  }, [
    handover.id,
    handover.revision,
    handover.plan,
    handover.sale_date,
    handover.current_mileage_km,
    handover.warranty_choice,
    handover.warranty_template_id,
    setError,
  ]);

  const currentSignature = draftSignature({
    saleDate,
    mileage,
    rows,
    warrantyChoice,
    warrantyTemplateId,
  });
  const savedSignature = draftSignature({
    saleDate: handover.sale_date ?? "",
    mileage:
      handover.current_mileage_km == null
        ? ""
        : String(handover.current_mileage_km),
    rows: planRowsFromItems(handover.plan),
    warrantyChoice: handover.warranty_choice,
    warrantyTemplateId: handover.warranty_template_id ?? "",
  });
  const dirty = currentSignature !== savedSignature;
  const reviewed = handover.reviewed_revision === handover.revision;

  const localIssues = useMemo(() => {
    const issues = planIssues(rows, planCopy);
    if (!saleDate) {
      issues.push(copy.setTheSaleDate);
    } else if (saleDate > serverToday()) {
      issues.push(copy.saleDateCannotBeInTheFuture);
    }
    if (!mileage.trim()) {
      issues.push(copy.setTheHandoverMileage);
    } else {
      const value = Number(mileage);
      if (!Number.isFinite(value) || value < 0) {
        issues.push(copy.enterAValidHandoverMileage);
      } else if (value < Math.floor(vehicle.mileage)) {
        issues.push(copy.handoverMileageCannotBeBelowTheLastRecorded);
      }
    }
    if (warrantyChoice === "undecided") {
      issues.push(copy.chooseReviewedWarrantyTermsOrNoWarranty);
    }
    if (warrantyChoice === "template" && !warrantyTemplateId) {
      issues.push(copy.selectAWarrantyTemplate);
    }
    return issues;
  }, [copy, planCopy, rows, saleDate, mileage, warrantyChoice, warrantyTemplateId, vehicle.mileage]);

  const serverIssues = handover.blocking_issues;
  const canReview =
    vehicle.status === "reserved" &&
    !dirty &&
    !reviewed &&
    !review.isPending &&
    localIssues.length === 0 &&
    serverIssues.length === 0;
  const canFinalize =
    canComplete &&
    vehicle.status === "reserved" &&
    reviewed &&
    !dirty &&
    acknowledged &&
    serverIssues.length === 0 &&
    !complete.isPending;

  function refreshChecks() {
    void queryClient.invalidateQueries({
      queryKey: ["fleet", "handover", orgId, handover.id],
    });
    void queryClient.invalidateQueries({
      queryKey: ["fleet", "handovers", orgId, vehicle.id],
    });
  }

  function handleConflict(cause: unknown) {
    if (
      cause instanceof ApiError &&
      ["handover_changed", "handover_not_ready", "review_required"].includes(
        cause.code,
      )
    ) {
      refreshChecks();
    }
    if (
      cause instanceof ApiError &&
      cause.code === "transfer_permission_required"
    ) {
      void queryClient.invalidateQueries({
        queryKey: ["fleet", "members", orgId],
      });
    }
  }

  async function saveDraft() {
    if (update.isPending) return;
    setError(null);
    setNotice(null);
    const saveIssues = planSaveIssues(rows);
    if (saveIssues.length) {
      setError(saveIssues[0]);
      return;
    }
    const mileageValue = mileage.trim() ? Number(mileage) : null;
    if (
      mileageValue != null &&
      (!Number.isFinite(mileageValue) || mileageValue < 0)
    ) {
      setError({ key: "enterAValidHandoverMileage" });
      return;
    }
    if (saleDate && saleDate > serverToday()) {
      setError({ key: "saleDateCannotBeInTheFuture" });
      return;
    }
    if (warrantyChoice === "template" && !warrantyTemplateId) {
      setError({ key: "selectAWarrantyTemplateOrChooseNoWarranty" });
      return;
    }
    try {
      await update.mutateAsync({
        handoverId: handover.id,
        ...draftPayload(
          saleDate,
          mileage,
          rows,
          warrantyChoice,
          warrantyTemplateId,
        ),
      });
      setNotice({ key: "draftSavedReviewTheLatestRevisionBeforeCompleting" });
    } catch (cause) {
      setError(handoverError(cause));
      handleConflict(cause);
    }
  }

  async function reviewDraft() {
    if (!canReview) return;
    setError(null);
    setNotice(null);
    try {
      await review.mutateAsync({
        handoverId: handover.id,
        revision: handover.revision,
      });
      setNotice({ key: "revisionReviewed2", values: { revision: String(handover.revision) } });
    } catch (cause) {
      setError(handoverError(cause));
      handleConflict(cause);
    }
  }

  async function completeHandover() {
    if (!canFinalize) return;
    setError(null);
    setNotice(null);
    try {
      const receipt = await complete.mutateAsync({
        handoverId: handover.id,
        reviewedRevision: handover.revision,
      });
      onCompleted(receipt);
    } catch (cause) {
      setError(handoverError(cause));
      handleConflict(cause);
    }
  }

  async function cancelDraft() {
    if (cancel.isPending) return;
    setCancelError(null);
    if (!cancelReason.trim()) {
      setCancelError({ key: "recordWhyThisHandoverIsBeingCancelled" });
      return;
    }
    try {
      await cancel.mutateAsync({
        handoverId: handover.id,
        reason: cancelReason.trim(),
      });
      setCancelOpen(false);
      setCancelReason("");
      refreshChecks();
    } catch (cause) {
      setCancelError(handoverError(cause));
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <section aria-labelledby="handover-buyer-title">
        <h3 id="handover-buyer-title" className="text-sm font-semibold text-ink">
          {copy.buyer}
        </h3>
        <div className="mt-2">
          <BuyerIdentity buyer={handover.buyer} />
        </div>
      </section>

      <section aria-labelledby="handover-date-title">
        <h3 id="handover-date-title" className="text-sm font-semibold text-ink">
          {copy.saleAndMileage}
        </h3>
        <div className="mt-2 grid gap-3 sm:grid-cols-2">
          <Input
            label={copy.saleDate}
            type="date"
            value={saleDate}
            max={serverToday()}
            disabled={update.isPending}
            onChange={(event) => {
              setSaleDate(event.target.value);
              setNotice(null);
              setError(null);
            }}
          />
          <Input
            label={copy.handoverMileageKm}
            type="number"
            min={0}
            step={1}
            inputMode="numeric"
            value={mileage}
            disabled={update.isPending}
            hint={formatMessage(copy.lastRecordedKm, { value: String(vehicle.mileage.toLocaleString(undefined, { maximumFractionDigits: 0 })) })}
            onChange={(event) => {
              setMileage(event.target.value);
              setNotice(null);
              setError(null);
            }}
          />
        </div>
      </section>

      <section aria-labelledby="handover-plan-title">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h3 id="handover-plan-title" className="text-sm font-semibold text-ink">
              {copy.maintenancePlanForTheBuyer}
            </h3>
            <p className="mt-1 text-xs text-ink-caption">
              {copy.theBuyerReceivesAnIndependentEditableCopyShowroom}
            </p>
          </div>
        </div>
        <div className="mt-3">
          <HandoverPlanEditor
            rows={rows}
            onChange={(next) => {
              setRows(next);
              setNotice(null);
              setError(null);
            }}
            disabled={update.isPending}
          />
        </div>
      </section>

      <section aria-labelledby="handover-warranty-title">
        <h3 id="handover-warranty-title" className="text-sm font-semibold text-ink">
          {copy.warranty}
        </h3>
        <p className="mt-1 text-xs text-ink-caption">
          {copy.makeAnExplicitChoiceCompletionIsBlockedWhile}
        </p>
        <div className="mt-3 flex flex-col gap-2">
          <label className="flex items-start gap-2 rounded-md border border-line-subtle bg-card px-3 py-2 text-sm text-ink">
            <input
              type="radio"
              name={`warranty-${handover.id}`}
              className="mt-0.5"
              checked={warrantyChoice === "none"}
              disabled={update.isPending}
              onChange={() => {
                setWarrantyChoice("none");
                setNotice(null);
              }}
            />
            <span>
              {copy.noWarranty}
              <span className="mt-0.5 block text-xs text-ink-caption">
                {copy.theBuyerReceivesNoWarrantyInstanceForThis}
              </span>
            </span>
          </label>
          <label className="flex items-start gap-2 rounded-md border border-line-subtle bg-card px-3 py-2 text-sm text-ink">
            <input
              type="radio"
              name={`warranty-${handover.id}`}
              className="mt-0.5"
              checked={warrantyChoice === "template"}
              disabled={update.isPending}
              onChange={() => {
                setWarrantyChoice("template");
                setNotice(null);
              }}
            />
            <span>
              {copy.reviewedWarrantyTerms}
              <span className="mt-0.5 block text-xs text-ink-caption">
                {copy.theSelectedTermsAndApprovedWorkshopsAreFrozen}
              </span>
            </span>
          </label>
        </div>

        {warrantyChoice === "template" ? (
          <div className="mt-3 flex flex-col gap-3">
            {templates.isLoading ? (
              <Skeleton className="h-11 w-full" />
            ) : templates.isError ? (
              <p role="alert" className="text-sm text-danger">
                {copy.couldNotLoadWarrantyTemplates}{" "}
                <button
                  type="button"
                  className="underline"
                  onClick={() => void templates.refetch()}
                >
                  {copy.retry}
                </button>
              </p>
            ) : (templates.data?.items.length ?? 0) === 0 ? (
              <p className="text-sm text-ink-caption">
                {copy.noWarrantyTemplatesExistYet}{" "}
                <Link href="/warranty-templates" className="underline">
                  {copy.createOne}
                </Link>{" "}
                {copy.orChooseNoWarranty}
              </p>
            ) : (
              <Select
                label={copy.warrantyTemplate}
                placeholder={copy.chooseReviewedTerms}
                value={warrantyTemplateId}
                options={(templates.data?.items ?? []).map((template) => ({
                  value: template.id,
                  label: formatMessage(copy.yrKm, { name: String(template.name), duration_years: String(template.duration_years), value3: String(template.mileage_limit_km.toLocaleString()) }),
                }))}
                disabled={update.isPending}
                onChange={(value) => {
                  setWarrantyTemplateId(value);
                  setNotice(null);
                }}
              />
            )}
          </div>
        ) : null}

        {handover.warranty ? (
          <div className="mt-3 rounded-md border border-line-subtle bg-card p-4">
            <p className="text-sm font-medium text-ink">
              {formatMessage(copy.frozenTerms, { name: String(handover.warranty.name ?? "") })}
            </p>
            <dl className="mt-2 grid gap-x-4 gap-y-1 text-xs text-ink-caption sm:grid-cols-2">
              <div className="flex gap-2">
                <dt>{copy.duration}</dt>
                <dd className="font-mono text-ink-muted">
                  {handover.warranty.duration_years}{" "}{copy.years}
                </dd>
              </div>
              <div className="flex gap-2">
                <dt>{copy.mileageLimit}</dt>
                <dd className="font-mono text-ink-muted">
                  {handover.warranty.mileage_limit_km.toLocaleString()}{" "}{copy.km}
                </dd>
              </div>
            </dl>
            {handover.warranty.coverage_categories.length ? (
              <p className="mt-2 text-xs text-ink-caption">
                {formatMessage(copy.coverage, { value: String(handover.warranty.coverage_categories.join(", ") ?? "") })}
              </p>
            ) : null}
            {handover.warranty.exclusions ? (
              <p className="mt-1 text-xs text-ink-caption">
                {formatMessage(copy.exclusions, { exclusions: String(handover.warranty.exclusions ?? "") })}
              </p>
            ) : null}
            {handover.warranty.approved_workshops.length ? (
              <p className="mt-1 text-xs text-ink-caption">
                {copy.approvedWorkshops}{" "}
                {handover.warranty.approved_workshops
                  .map((workshop) => workshop.name)
                  .join(", ")}
              </p>
            ) : null}
          </div>
        ) : null}
      </section>

      <section aria-labelledby="handover-readiness-title">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3
            id="handover-readiness-title"
            className="text-sm font-semibold text-ink"
          >
            {copy.readiness}
          </h3>
          <Button type="button" variant="ghost" size="sm" onClick={refreshChecks}>
            {copy.refreshChecks}
          </Button>
        </div>

        {dirty ? (
          <div className="mt-2 rounded-md bg-warning-dim px-3 py-2 text-sm text-warning">
            <p className="font-medium">{copy.unsavedChanges}</p>
            <p className="mt-0.5 text-xs">
              {copy.savedReadinessChecksBelowDoNotIncludeThese}
            </p>
            {localIssues.length ? (
              <ul className="mt-2 list-disc space-y-1 pl-5 text-xs">
                {localIssues.map((issue) => (
                  <li key={issue}>{issue}</li>
                ))}
              </ul>
            ) : null}
          </div>
        ) : serverIssues.length ? (
          <ul className="mt-2 list-disc space-y-2 rounded-md bg-warning-dim px-5 py-3 text-sm text-warning">
            {serverIssues.map((issue) => (
              <li key={issue.code}>
                <span>{issue.message}</span>
                {issue.details?.work_order_ids?.length ? (
                  <span className="mt-1 flex flex-wrap gap-2 text-xs">
                    {issue.details.work_order_ids.map((id) => (
                      <Link
                        key={id}
                        href={`/work-orders#order-${id}`}
                        className="font-mono underline"
                      >
                        {id.slice(0, 8)}
                      </Link>
                    ))}
                  </span>
                ) : null}
              </li>
            ))}
          </ul>
        ) : (
          <p className="mt-2 text-sm text-ink-caption">
            {copy.noBlockingIssuesReviewThisRevisionToAuthorize}
          </p>
        )}

        {reviewed ? (
          <p className="mt-3 text-sm text-success">
            {formatMessage(copy.revisionReviewed, { reviewed_revision: String(handover.reviewed_revision ?? "") })}
            {handover.reviewed_at
              ? ` \u00b7 ${formatDateTime(handover.reviewed_at)}`
              : ""}
            .
          </p>
        ) : null}

        <div className="mt-4 flex flex-wrap gap-2">
          <Button
            type="button"
            variant="secondary"
            onClick={() => void saveDraft()}
            disabled={!dirty || update.isPending}
          >
            {update.isPending ? copy.saving : copy.saveDraft}
          </Button>
          <Button
            type="button"
            onClick={() => void reviewDraft()}
            disabled={!canReview}
          >
            {review.isPending ? copy.reviewing : copy.reviewRevision}
          </Button>
          <Button
            type="button"
            variant="destructive"
            onClick={() => {
              setCancelError(null);
              setCancelOpen(true);
            }}
            disabled={cancel.isPending}
          >
            {copy.cancelDraft}
          </Button>
        </div>
        {!dirty && !reviewed && !canReview && !review.isPending ? (
          <p className="mt-2 text-xs text-ink-caption">
            {copy.resolveBlockingIssuesBeforeReviewing}
          </p>
        ) : null}
        {dirty ? (
          <p className="mt-2 text-xs text-ink-caption">
            {copy.saveTheDraftToRefreshReadinessChecksAnd}
          </p>
        ) : null}
      </section>

      <section aria-labelledby="handover-summary-title">
        <h3 id="handover-summary-title" className="text-sm font-semibold text-ink">
          {copy.reviewSummary}
        </h3>
        <dl className="mt-2 grid gap-3 rounded-md border border-line-subtle bg-card p-4 text-sm sm:grid-cols-2">
          <div>
            <dt className="text-xs text-ink-caption">{copy.buyer}</dt>
            <dd className="mt-0.5 text-ink">{buyerLabel(handover.buyer, copy.matchedAccount)}</dd>
            <dd className="text-xs text-ink-caption">
              {handover.buyer.email_masked ?? copy.emailUnavailable}{" "}{copy.u00b7}{" "}
              <span className="font-mono">{handover.buyer.user_id}</span>
            </dd>
          </div>
          <div>
            <dt className="text-xs text-ink-caption">{copy.vehicle}</dt>
            <dd className="mt-0.5 text-ink">
              {vehicle.year} {vehicle.make} {vehicle.model}
            </dd>
            <dd className="text-xs text-ink-caption">
              <span className="font-mono">{vehicle.license_plate}</span>{" "}{copy.u00b7}{" "}
              <span className="font-mono">{vehicle.vin}</span>
            </dd>
          </div>
          <div>
            <dt className="text-xs text-ink-caption">{copy.saleDate}</dt>
            <dd className="mt-0.5 font-mono text-ink">
              {saleDate ? formatDate(saleDate) : copy.notSet}
            </dd>
          </div>
          <div>
            <dt className="text-xs text-ink-caption">{copy.handoverMileage}</dt>
            <dd className="mt-0.5 font-mono text-ink">
              {mileage.trim()
                ? formatMessage(copy.km2, { value: String(Number(mileage).toLocaleString(undefined, { maximumFractionDigits: 0 })) })
                : copy.notSet}
            </dd>
          </div>
          <div className="sm:col-span-2">
            <dt className="text-xs text-ink-caption">{copy.warranty}</dt>
            <dd className="mt-0.5 text-ink">
              {warrantyChoice === "template"
                ? handover.warranty?.name ?? copy.reviewedTermsSelected
                : warrantyChoice === "none"
                  ? copy.noWarranty
                  : copy.notChosen}
            </dd>
          </div>
          <div className="sm:col-span-2">
            <dt className="text-xs text-ink-caption">{copy.maintenancePlan}</dt>
            <dd className="mt-1">
              <PlanSummary plan={planItemsFromRows(rows)} />
            </dd>
          </div>
        </dl>
      </section>

      <section aria-labelledby="handover-finalize-title">
        <h3 id="handover-finalize-title" className="text-sm font-semibold text-ink">
          {copy.finalize}
        </h3>
        {canComplete ? (
          <>
            <label className="mt-2 flex items-start gap-2 text-sm text-ink">
              <input
                type="checkbox"
                className="mt-0.5"
                checked={acknowledged}
                onChange={(event) => setAcknowledged(event.target.checked)}
              />
              <span>
                {copy.iCheckedTheRecipientAndVehicleDetailsWith}
              </span>
            </label>
            <div className="mt-3">
              <Button
                type="button"
                onClick={() => void completeHandover()}
                disabled={!canFinalize}
              >
                {complete.isPending ? copy.completing : copy.completeHandover}
              </Button>
            </div>
            {!reviewed ? (
              <p className="mt-2 text-xs text-ink-caption">
                {copy.reviewTheCurrentRevisionBeforeCompleting}
              </p>
            ) : dirty ? (
              <p className="mt-2 text-xs text-ink-caption">
                {copy.saveYourChangesAndReviewTheNewRevision}
              </p>
            ) : !acknowledged ? (
              <p className="mt-2 text-xs text-ink-caption">
                {copy.confirmTheFinalCheckToEnableCompletion}
              </p>
            ) : null}
          </>
        ) : (
          <p className="mt-2 text-sm text-ink-caption">
            {copy.aManagerWithHandoverCompletionPermissionOrAn}
          </p>
        )}
      </section>

      {notice ? (
        <p role="status" className="rounded-md bg-success-dim px-3 py-2 text-sm text-success">
          {notice}
        </p>
      ) : null}
      {error ? (
        <p role="alert" className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">
          {error}
        </p>
      ) : null}

      <FleetModal
        open={cancelOpen}
        onClose={() => {
          if (!cancel.isPending) setCancelOpen(false);
        }}
        title={copy.cancelHandoverDraft}
        confirmLabel={copy.cancelDraft}
        destructive
        loading={cancel.isPending}
        onSubmit={() => void cancelDraft()}
      >
        <div className="flex flex-col gap-3">
          <p>
            {copy.theVehicleStaysReservedInTheShowroomA}
          </p>
          <label className="flex flex-col gap-1.5 text-xs font-medium text-ink-caption">
            {copy.reason}
            <textarea
              className="min-h-24 rounded-md border border-line-strong bg-field p-3 text-sm text-ink focus-visible:outline-2 focus-visible:outline-focus"
              rows={3}
              maxLength={1000}
              value={cancelReason}
              onChange={(event) => {
                setCancelReason(event.target.value);
                setCancelError(null);
              }}
            />
          </label>
          {cancelError ? (
            <p role="alert" className="text-sm text-danger">
              {cancelError}
            </p>
          ) : null}
        </div>
      </FleetModal>
    </div>
  );
}

// \u2500\u2500\u2500 Completed receipt \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

function HandoverCompleted({
  detail,
  receipt,
  vehicle,
}: {
  detail: VehicleHandoverDetail | null;
  receipt: HandoverCompletion | null;
  vehicle: FleetVehicle;
}) {
  const copy = useFleetCopy("handoverPanel");
  const result = receipt ?? (detail?.result as HandoverCompletion | null) ?? null;
  const buyer = detail?.buyer;
  const saleDate = result?.sale_date ?? detail?.sale_date ?? null;
  const mileage = result?.current_mileage_km ?? detail?.current_mileage_km ?? null;
  const completedAt = result?.completed_at ?? detail?.completed_at ?? null;
  const planCount = result?.plan_item_ids?.length ?? detail?.plan.length ?? 0;
  const warranty =
    result?.warranty_instance_id ?? detail?.warranty_template_id ?? null;

  return (
    <div className="flex flex-col gap-4">
      <div className="rounded-md bg-success-dim px-3 py-2 text-sm text-success">
        <p className="font-medium">{copy.handoverComplete}</p>
        <p className="mt-0.5 text-xs">
          {copy.ownershipMovedToTheBuyerAndTheShowroom}
          {receipt?.idempotent
            ? copy.thisWasARepeatedRequestNoSecondTransfer
            : ""}
        </p>
      </div>

      <dl className="grid gap-3 rounded-md border border-line-subtle bg-card p-4 text-sm sm:grid-cols-2">
        <div>
          <dt className="text-xs text-ink-caption">{copy.vehicle}</dt>
          <dd className="mt-0.5 text-ink">
            {vehicle.year} {vehicle.make} {vehicle.model}{" "}{copy.u00b7}{" "}
            <span className="font-mono">{vehicle.license_plate}</span>
          </dd>
        </div>
        <div>
          <dt className="text-xs text-ink-caption">{copy.buyer}</dt>
          <dd className="mt-0.5 text-ink">
            {buyer ? buyerLabel(buyer, copy.matchedAccount) : result?.buyer_user_id ?? "\u2014"}
          </dd>
          {buyer?.email_masked ? (
            <dd className="text-xs text-ink-caption">{buyer.email_masked}</dd>
          ) : null}
        </div>
        <div>
          <dt className="text-xs text-ink-caption">{copy.saleDate}</dt>
          <dd className="mt-0.5 font-mono text-ink">
            {saleDate ? formatDate(saleDate) : "\u2014"}
          </dd>
        </div>
        <div>
          <dt className="text-xs text-ink-caption">{copy.handoverMileage}</dt>
          <dd className="mt-0.5 font-mono text-ink">
            {mileage == null
              ? "\u2014"
              : formatMessage(copy.km3, { mileage: String(mileage.toLocaleString(undefined, { maximumFractionDigits: 0 })) })}
          </dd>
        </div>
        <div>
          <dt className="text-xs text-ink-caption">{copy.buyerPlanItems}</dt>
          <dd className="mt-0.5 font-mono text-ink">{planCount}</dd>
        </div>
        <div>
          <dt className="text-xs text-ink-caption">{copy.warranty}</dt>
          <dd className="mt-0.5 text-ink">
            {warranty ? copy.warrantyInstanceCreated : copy.noWarranty}
          </dd>
        </div>
        <div className="sm:col-span-2">
          <dt className="text-xs text-ink-caption">{copy.completed}</dt>
          <dd className="mt-0.5 font-mono text-ink">
            {completedAt ? formatDateTime(completedAt) : "\u2014"}
          </dd>
        </div>
      </dl>

      {receipt?.delivery ? (
        <p className="text-xs text-ink-caption">
          {formatMessage(copy.buyerDeliveryEventsDelivered, { delivered: String(receipt.delivery.delivered ?? "") })}
          {receipt.delivery.queued ? formatMessage(copy.queued, { queued: String(receipt.delivery.queued) }) : ""}.
        </p>
      ) : null}

      <div className="flex flex-wrap gap-2">
        <Link
          href="/transferred"
          className="inline-flex h-11 items-center rounded-md border border-line-strong bg-card px-5 font-display text-sm font-semibold text-ink transition-colors hover:bg-skeleton"
        >
          {copy.viewTransferAudit}
        </Link>
        <Link
          href="/vehicles"
          className="inline-flex h-11 items-center rounded-md border border-line-strong bg-card px-5 font-display text-sm font-semibold text-ink transition-colors hover:bg-skeleton"
        >
          {copy.backToInventory}
        </Link>
      </div>
    </div>
  );
}

// \u2500\u2500\u2500 Panel \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

export function HandoverPanel({
  orgId,
  vehicle,
  planItems,
  canManage,
}: {
  orgId: string | null;
  vehicle: FleetVehicle;
  planItems: VehiclePlanItem[];
  canManage: boolean;
}) {
  const copy = useFleetCopy("handoverPanel");
  const { user } = useSession();
  const role = useOrgRole();
  const queryClient = useQueryClient();
  const handovers = useVehicleHandovers(orgId, canManage ? vehicle.id : null);
  const latest = handovers.data?.items[0] ?? null;
  const detail = useHandover(orgId, latest?.id ?? null);
  const members = useMembers(orgId, canManage);
  const ownMembership = members.data?.items.find(
    (member) => member.user_id === user?.id,
  );
  const canComplete =
    role === "org_admin" ||
    (role === "org_manager" && ownMembership?.can_complete_handover === true);
  const [receipt, setReceipt] = useState<HandoverCompletion | null>(null);

  if (!canManage) return null;

  const loading =
    handovers.isLoading || (latest !== null && detail.isLoading);
  const activeDetail = detail.data ?? null;
  const hasOpenHandover =
    latest?.status === "draft" ||
    activeDetail?.status === "draft" ||
    activeDetail?.status === "completed" ||
    receipt !== null;

  // A showroom vehicle only exposes handover preparation while reserved, but an
  // existing draft or completed receipt must stay reachable so staff can cancel
  // it or read the result after eligibility changes.
  if (vehicle.status !== "reserved" && !hasOpenHandover) return null;

  const status = receipt
    ? "completed"
    : activeDetail?.status ?? latest?.status ?? null;

  let content: React.ReactNode;
  if (loading) {
    content = <Skeleton className="h-32 w-full" />;
  } else if (receipt || activeDetail?.status === "completed") {
    content = (
      <HandoverCompleted
        detail={activeDetail}
        receipt={receipt}
        vehicle={vehicle}
      />
    );
  } else if (activeDetail?.status === "draft") {
    content = (
      <HandoverDraft
        orgId={orgId}
        vehicle={vehicle}
        handover={activeDetail}
        canComplete={canComplete}
        onCompleted={setReceipt}
      />
    );
  } else {
    content = (
      <div className="flex flex-col gap-4">
        {activeDetail?.status === "cancelled" ? (
          <div className="rounded-md bg-panel px-3 py-2 text-sm text-ink-caption">
            <p className="font-medium text-ink">{copy.previousHandoverCancelled}</p>
            <p className="mt-0.5 text-xs">
              {activeDetail.cancellation_reason ?? copy.noReasonRecorded}
              {activeDetail.cancelled_at
                ? ` \u00b7 ${formatDateTime(activeDetail.cancelled_at)}`
                : ""}
            </p>
          </div>
        ) : null}
        <StartHandover orgId={orgId} vehicle={vehicle} planItems={planItems} />
      </div>
    );
  }

  return (
    <section
      aria-labelledby="handover-title"
      className="rounded-lg border border-line-subtle bg-panel p-5"
    >
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h2
            id="handover-title"
            className="font-display text-base font-semibold text-ink"
          >
            {copy.buyerHandover}
          </h2>
          <p className="mt-1 max-w-2xl text-sm text-ink-caption">
            {copy.prepareTheBuyerReviewedMaintenancePlanAndWarranty}
          </p>
        </div>
        <HandoverHeader status={status} revision={activeDetail?.revision} />
      </div>
      {vehicle.status !== "reserved" && activeDetail?.status === "draft" ? (
        <p
          role="alert"
          className="mt-4 rounded-md bg-warning-dim px-3 py-2 text-sm text-warning"
        >
          {copy.thisVehicleIsNoLongerReservedSoThe}
        </p>
      ) : null}
      {detail.isError ? (
        <p role="alert" className="mt-4 text-sm text-danger">
          {copy.couldNotLoadTheHandover}{" "}
          <button
            type="button"
            className="underline"
            onClick={() => {
              void queryClient.invalidateQueries({
                queryKey: ["fleet", "handovers", orgId, vehicle.id],
              });
              if (latest?.id) {
                void queryClient.invalidateQueries({
                  queryKey: ["fleet", "handover", orgId, latest.id],
                });
              }
            }}
          >
            {copy.retry}
          </button>
        </p>
      ) : (
        <div className="mt-5">{content}</div>
      )}
    </section>
  );
}
