"use client";

import { formatMessage, lookupLabel } from "@/i18n/format";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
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
  useApproveWorkshop,
  useRevokeWorkshop,
  useWorkshops,
} from "@/lib/api/hooks";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import { formatDate } from "@dco/ui/lib/format";

export default function WorkshopsPage() {
  const copy = useFleetCopy("workshops");
  const orgId = useOrgId();
  const role = useOrgRole();
  const isAdmin = role === "org_admin";

  const { data, isLoading } = useWorkshops(orgId);
  const approve = useApproveWorkshop(orgId);
  const revoke = useRevokeWorkshop(orgId);

  const [showAdd, setShowAdd] = useState(false);
  const [partnerId, setPartnerId] = useState("");
  const [error, setError] = useFleetMessageState("workshops", null);

  async function onApprove() {
    setError(null);
    const id = partnerId.trim();
    if (!id) {
      setError({ key: "partnerIdIsRequired" });
      return;
    }
    try {
      await approve.mutateAsync(id);
      setShowAdd(false);
      setPartnerId("");
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "approvalFailed" });
    }
  }

  const workshops = data?.items ?? [];
  const verified = workshops.filter((w) => w.status === "verified").length;

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="workshops"
        title={copy.workshops}
        meta={workshops.length ? formatMessage(copy.approvedVerified, { length: String(workshops.length), verified: String(verified) }) : undefined}
        description={copy.approvedWorkshopPartnersForWarrantyCoverageAndService}
        actions={
          isAdmin ? <Button onClick={() => setShowAdd(true)}>{copy.approveWorkshop}</Button> : null
        }
      />

      <Card>
        <SectionHeading title={copy.approvedWorkshops} count={workshops.length} />
        {isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={3} cols={5} />
          </div>
        ) : workshops.length === 0 ? (
          <EmptyState
            title={copy.noApprovedWorkshops}
            description={copy.approveVerifiedWorkshopPartnersByTheirPartnerId}
          />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>{copy.name}</TableHeadCell>
                <TableHeadCell>{copy.contact}</TableHeadCell>
                <TableHeadCell>{copy.status}</TableHeadCell>
                <TableHeadCell>{copy.added}</TableHeadCell>
                <TableHeadCell />
              </TableRow>
            </TableHead>
            <TableBody>
              {workshops.map((workshop) => (
                <TableRow key={workshop.id}>
                  <TableCell className="font-medium text-ink">{workshop.name}</TableCell>
                  <TableCell>
                    <p className="text-xs text-ink">{workshop.contact_email ?? "—"}</p>
                    <p className="text-xs text-ink-caption">{workshop.contact_phone ?? ""}</p>
                  </TableCell>
                  <TableCell>
                    <Badge tone={workshop.status === "verified" ? "success" : "warning"}>
                      {lookupLabel(copy.statuses, workshop.status) ?? workshop.status}
                    </Badge>
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {workshop.added_at ? formatDate(workshop.added_at) : "—"}
                  </TableCell>
                  <TableCell className="text-right">
                    {isAdmin ? (
                      <Button
                        size="sm"
                        variant="destructive"
                        onClick={() => void revoke.mutateAsync(workshop.id)}
                        disabled={revoke.isPending}
                      >
                        {copy.revoke}
                      </Button>
                    ) : null}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      <FleetModal
        open={showAdd}
        onClose={() => setShowAdd(false)}
        title={copy.approveWorkshop}
        confirmLabel={copy.approve}
        loading={approve.isPending}
        onSubmit={() => void onApprove()}
      >
        <div className="flex flex-col gap-3">
          <Input
            label={copy.workshopPartnerIdUuid}
            value={partnerId}
            onChange={(e) => setPartnerId(e.target.value)}
            hint={copy.mustBeAVerifiedWorkshopPartnerProvisionedBy}
          />
          {error ? (
            <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
          ) : null}
        </div>
      </FleetModal>
    </div>
  );
}
