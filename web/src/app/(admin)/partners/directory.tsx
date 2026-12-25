"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { PartnerDialog } from "./dialog";
import Link from "next/link";
import { AdminGuideHeader } from "@/components/layout/admin-guide-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { Select } from "@dco/ui/components/select";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SearchInput } from "@dco/ui/components/search-input";
import {
  Table,
  TableHead,
  TableBody,
  TableRow,
  TableHeadCell,
  TableCell,
} from "@dco/ui/components/table";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { SectionHeading } from "@dco/ui/components/section-heading";
import {
  PartnerStatusBadge,
  PartnerTypeBadge,
} from "@/components/ui/status-badge";
import { useAdminPartners } from "@/lib/api/hooks";
import { formatDate } from "@dco/ui/lib/format";

export function PartnerDirectory({ initialCreate = false }: { initialCreate?: boolean }) {
  const router = useRouter();
  const [showCreate, setShowCreate] = useState(initialCreate);
  const [q, setQ] = useState("");
  const [type, setType] = useState("");
  const [status, setStatus] = useState("");

  const { data, isLoading, error } = useAdminPartners({
    q: q || undefined,
    type: type || undefined,
    status: status || undefined,
  });

  const partners = data?.items ?? [];
  const filtered = Boolean(q || type || status);

  return (
    <div className="flex flex-col gap-6">
      <AdminGuideHeader guide="partners"
        title="Partners"
        meta={
          partners.length
            ? filtered
              ? `${partners.length} matching partners`
              : `${partners.length} partners`
            : undefined
        }
        description="Workshop and insurer onboarding records"
        actions={<Button onClick={() => setShowCreate(true)}>Add partner</Button>}
      />

      <div className="flex flex-wrap items-end gap-3">
        <SearchInput
          value={q}
          onChange={setQ}
          placeholder="Search partners..."
          className="w-full sm:w-72"
        />
        <Select
          label="Type"
          placeholder="All types"
          options={[
            { value: "workshop", label: "Workshop" },
            { value: "insurer", label: "Insurer" },
          ]}
          value={type}
          onChange={setType}
          className="w-full sm:w-40"
        />
        <Select
          label="Status"
          placeholder="All statuses"
          options={[
            { value: "draft", label: "Draft" },
            { value: "pending_verification", label: "Pending" },
            { value: "verified", label: "Verified" },
            { value: "rejected", label: "Rejected" },
          ]}
          value={status}
          onChange={setStatus}
          className="w-full sm:w-44"
        />
      </div>

      <Card>
        <SectionHeading title="Partners" count={partners.length} />
        {error ? (
          <p className="p-5 text-sm text-danger" role="alert">
            Failed to load partners. Please try again.
          </p>
        ) : isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={3} cols={6} />
          </div>
        ) : partners.length === 0 ? (
          <EmptyState
            title="No partners found"
            description={
              filtered
                ? "Try adjusting your search or filters."
                : "Add a workshop or insurer to start reviewing their verification status."
            }
          />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>Name</TableHeadCell>
                <TableHeadCell>Type</TableHeadCell>
                <TableHeadCell>Status</TableHeadCell>
                <TableHeadCell>Email</TableHeadCell>
                <TableHeadCell>Phone</TableHeadCell>
                <TableHeadCell>Updated</TableHeadCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {partners.map((partner) => (
                <TableRow key={partner.id}>
                  <TableCell>
                    <Link
                      href={`/partners/${partner.id}`}
                      className="font-medium text-ink transition-colors hover:text-gold"
                    >
                      {partner.name}
                    </Link>
                  </TableCell>
                  <TableCell>
                    <PartnerTypeBadge type={partner.type} />
                  </TableCell>
                  <TableCell>
                    <PartnerStatusBadge status={partner.status} />
                  </TableCell>
                  <TableCell className="text-ink-muted">
                    {partner.contact_email ?? "—"}
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-muted">
                    {partner.contact_phone ?? "—"}
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {partner.updated_at ? formatDate(partner.updated_at) : "—"}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      {showCreate && (
        <PartnerDialog
          onClose={() => initialCreate ? router.replace("/partners") : setShowCreate(false)}
        />
      )}
    </div>
  );
}
