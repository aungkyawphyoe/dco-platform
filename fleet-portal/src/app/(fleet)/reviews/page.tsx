"use client";

import { formatMessage, lookupLabel } from "@/i18n/format";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useMembers, useVehicles } from "@/lib/api/hooks";
import { apiGet, apiPost } from "@/lib/api/client";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { Badge } from "@dco/ui/components/badge";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Skeleton } from "@dco/ui/components/skeleton";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { DataPlate } from "@dco/ui/components/data-plate";
import { formatDateTime } from "@dco/ui/lib/format";

interface Review {
  id: string;
  vehicle_id: string;
  submitted_by: string;
  reason: string;
  status: string;
  created_at: string;
  operation: { entity_type: string; entity_id: string; op: string; payload: Record<string, unknown> };
}
const resources: Record<string, string> = { expense: "expenses", service_record: "service-records", fuel_log: "fuel-logs", document: "documents", part: "parts" };

function Fields({ record }: { record: Record<string, unknown> }) {
  const labels = useFleetCopy("reviews").recordFields;
  return <dl className="grid grid-cols-2 gap-3 text-sm">{Object.entries(record).filter(([key]) => lookupLabel(labels, key)).map(([key, value]) =>
    <div key={key}><dt className="text-xs text-ink-caption">{lookupLabel(labels, key)}</dt><dd className="mt-0.5">{Array.isArray(value)
      ? value.map((item, index) => <div key={index}>{item && typeof item === "object" ? <Fields record={item as Record<string, unknown>} /> : String(item)}</div>)
      : value == null ? "—" : String(value)}</dd></div>)}</dl>;
}

function titleize(value: string) {
  const words = value.replaceAll("_", " ");
  return words.charAt(0).toUpperCase() + words.slice(1);
}

export default function ReviewsPage() {
  const copy = useFleetCopy("reviews");
  const orgId = useOrgId();
  const role = useOrgRole();
  const client = useQueryClient();
  const { data: vehicles } = useVehicles(orgId);
  const { data: members } = useMembers(orgId);
  const [error, setError] = useFleetMessageState("reviews", null);
  const [busy, setBusy] = useState<string | null>(null);
  const [comparison, setComparison] = useState<{ id: string; record: Record<string, unknown> | null } | null>(null);
  const reviews = useQuery({ queryKey: ["reviews", orgId], enabled: !!orgId && role === "org_admin",
    queryFn: () => apiGet<{ items: Review[] }>(`/organizations/${orgId}/reviews`) });

  async function inspect(review: Review) {
    setBusy(review.id); setError(null);
    try {
      if (review.operation.entity_type === "trip") {
        const records = await apiGet<{ items: Record<string, unknown>[] }>(
          `/organizations/${orgId}/trips?trip_id=${review.operation.entity_id}`);
        setComparison({ id: review.id, record: records.items[0] ?? null });
        return;
      }
      const records = await apiGet<{ items: Record<string, unknown>[] }>(`/organizations/${orgId}/records/vehicles/${review.vehicle_id}/${resources[review.operation.entity_type]}`);
      setComparison({ id: review.id, record: records.items.find(row => row.id === review.operation.entity_id) ?? null });
    } catch (err) { setError(err instanceof Error ? err.message : { key: "unableToLoadCurrentRecord" }); }
    finally { setBusy(null); }
  }

  async function decide(review: Review, decision: "accept" | "reject") {
    setBusy(review.id); setError(null);
    try {
      await apiPost(`/organizations/${orgId}/reviews/${review.id}/decision`, { decision,
        ...(decision === "accept" ? { expected_revision: comparison?.record?.revision ?? null } : {}) });
      setComparison(null);
      await client.invalidateQueries({ queryKey: ["reviews", orgId] });
      await client.invalidateQueries({ queryKey: ["fleet", "trips", orgId] });
      await client.invalidateQueries({ queryKey: ["fleet", "currency", orgId] });
    } catch (err) { setError(err instanceof Error ? err.message : { key: "unableToSaveDecision" }); }
    finally { setBusy(null); }
  }

  if (role !== "org_admin") {
    return (
      <EmptyState
        title={copy.fleetAdminAccessRequired}
        description={copy.onlyTheFleetAdminCanDecidePendingSubmissions}
      />
    );
  }

  const items = reviews.data?.items ?? [];
  const pending = items.filter((r) => r.status === "pending").length;

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="submissions"
        title={copy.submissionsReview}
        meta={
          items.length
            ? formatMessage(copy.waitingForADecision, { pending: String(pending) })
            : copy.offlineLogsAndConflictingCorrectionsArriveHere
        }
      />

      {error || reviews.error ? (
        <Card className="p-4 text-sm text-danger">
          {error ?? reviews.error?.message}
        </Card>
      ) : null}

      {reviews.isLoading ? (
        <>
          <Skeleton className="h-40 w-full" />
          <Skeleton className="h-40 w-full" />
        </>
      ) : items.length === 0 ? (
        <Card>
          <EmptyState
            title={copy.nothingToReview}
            description={copy.logsRecordedOfflineOrCorrectionsThatConflictWith}
          />
        </Card>
      ) : (
        items.map((review) => {
          const vehicleName =
            vehicles?.items.find((v) => v.id === review.vehicle_id)?.name ?? copy.formerFleetVehicle;
          const submitter =
            members?.items.find((m) => m.user_id === review.submitted_by)?.display_name ??
            copy.formerFleetMember;
          return (
            <Card key={review.id}>
              <SectionHeading title={lookupLabel(copy.reviewLabels, review.operation.entity_type) ?? titleize(review.operation.entity_type)}>
                <div className="flex items-center gap-2">
                  <span className="text-xs text-ink-caption">
                    {lookupLabel(copy.reviewLabels, review.operation.op) ?? titleize(review.operation.op)}
                  </span>
                  <Badge tone={review.status === "pending" ? "warning" : "neutral"}>
                    {lookupLabel(copy.reviewLabels, review.status) ?? review.status}
                  </Badge>
                </div>
              </SectionHeading>

              <div className="flex flex-col gap-5 p-5">
                <DataPlate
                  className=""
                  fields={[
                    { label: copy.vehicle, value: vehicleName },
                    { label: copy.submittedBy, value: submitter },
                    {
                      label: copy.received,
                      value: formatDateTime(review.created_at),
                      mono: true,
                    },
                  ]}
                />

                <p className="max-w-2xl text-sm text-ink-muted">
                  {titleize(review.reason)}.
                </p>

                <div>
                  <p className="text-xs font-medium text-ink">{copy.proposedChange}</p>
                  <div className="mt-2 rounded-lg border border-line-subtle bg-panel p-4">
                    <Fields record={review.operation.payload} />
                  </div>
                </div>

                {comparison?.id === review.id ? (
                  <div>
                    <p className="text-xs font-medium text-ink">{copy.currentRecord}</p>
                    <div className="mt-2 rounded-lg border border-line-subtle bg-panel p-4">
                      {comparison.record ? (
                        <Fields record={comparison.record} />
                      ) : (
                        <p className="text-sm text-ink-caption">{copy.thisIsANewRecord}</p>
                      )}
                    </div>
                  </div>
                ) : null}

                {review.status === "pending" ? (
                  <div className="flex flex-wrap gap-3">
                    {comparison?.id === review.id ? (
                      <Button disabled={busy !== null} onClick={() => void decide(review, "accept")}>
                        {copy.accept}{" "}{review.operation.op === "delete" ? copy.deletion : copy.submission}
                      </Button>
                    ) : (
                      <Button
                        variant="secondary"
                        disabled={busy !== null}
                        onClick={() => void inspect(review)}
                      >
                        {copy.compareWithCurrentRecord}
                      </Button>
                    )}
                    <Button
                      variant="destructive"
                      disabled={busy !== null}
                      onClick={() => void decide(review, "reject")}
                    >
                      {copy.reject}
                    </Button>
                  </div>
                ) : null}
              </div>
            </Card>
          );
        })
      )}
    </div>
  );
}
