"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { CreateOrganizationDialog } from "./dialog";
import Link from "next/link";
import { AdminGuideHeader } from "@/components/layout/admin-guide-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { Select } from "@dco/ui/components/select";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SearchInput } from "@dco/ui/components/search-input";
import { SectionHeading } from "@dco/ui/components/section-heading";
import {
  Table,
  TableHead,
  TableBody,
  TableRow,
  TableHeadCell,
  TableCell,
} from "@dco/ui/components/table";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import {
  OrganizationStatusBadge,
  OrganizationTypeBadge,
} from "@/components/ui/status-badge";
import { useAdminOrganizations } from "@/lib/api/hooks";
import { formatDate } from "@dco/ui/lib/format";

export function OrganizationDirectory({ initialCreate = false }: { initialCreate?: boolean }) {
  const router = useRouter();
  const [showCreate, setShowCreate] = useState(initialCreate);
  const [q, setQ] = useState("");
  const [status, setStatus] = useState("");

  const { data, isLoading, error } = useAdminOrganizations({
    q: q || undefined,
    status: status || undefined,
  });

  const organizations = data?.items ?? [];
  const filtered = Boolean(q || status);

  return (
    <div className="flex flex-col gap-6">
      <AdminGuideHeader guide="organizations"
        title="Organizations"
        meta={
          organizations.length
            ? filtered
              ? `${organizations.length} matching organizations`
              : `${organizations.length} organizations`
            : undefined
        }
        description="Enterprise fleet organizations and their Org Admin accounts"
        actions={<Button onClick={() => setShowCreate(true)}>New organization</Button>}
      />

      <div className="flex flex-wrap items-end gap-3">
        <SearchInput
          value={q}
          onChange={setQ}
          placeholder="Search by name or contact email..."
          className="w-full sm:w-72"
        />
        <Select
          label="Status"
          placeholder="All statuses"
          options={[
            { value: "pending", label: "Pending" },
            { value: "active", label: "Active" },
            { value: "suspended", label: "Suspended" },
            { value: "archived", label: "Archived" },
          ]}
          value={status}
          onChange={setStatus}
          className="w-full sm:w-44"
        />
      </div>

      <Card>
        <SectionHeading title="Organizations" count={organizations.length} />
        {error ? (
          <p className="p-5 text-sm text-danger" role="alert">
            Failed to load organizations. Please try again.
          </p>
        ) : isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={3} cols={6} />
          </div>
        ) : organizations.length === 0 ? (
          <EmptyState
            title="No organizations found"
            description={
              filtered
                ? "Try adjusting your search or filters."
                : "Create an organization and assign an administrator to set up Fleet access."
            }
          />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>Name</TableHeadCell>
                <TableHeadCell>Type</TableHeadCell>
                <TableHeadCell>Status</TableHeadCell>
                <TableHeadCell>Org Admin</TableHeadCell>
                <TableHeadCell>Contact</TableHeadCell>
                <TableHeadCell>Created</TableHeadCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {organizations.map((organization) => (
                <TableRow key={organization.id}>
                  <TableCell>
                    <Link
                      href={`/organizations/${organization.id}`}
                      className="font-medium text-ink transition-colors hover:text-gold"
                    >
                      {organization.name}
                    </Link>
                  </TableCell>
                  <TableCell>
                    <OrganizationTypeBadge type={organization.type} />
                  </TableCell>
                  <TableCell>
                    <OrganizationStatusBadge status={organization.status} />
                  </TableCell>
                  <TableCell className="text-ink-muted">
                    {organization.admin_email ?? "—"}
                  </TableCell>
                  <TableCell className="text-ink-muted">
                    {organization.contact_email ?? "—"}
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {formatDate(organization.created_at)}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      {showCreate && (
        <CreateOrganizationDialog
          onClose={() => initialCreate ? router.replace("/organizations") : setShowCreate(false)}
        />
      )}
    </div>
  );
}
