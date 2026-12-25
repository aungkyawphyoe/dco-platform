"use client";

import { use, useState } from "react";
import { PartnerDialog } from "../dialog";
import { DataPlate } from "@dco/ui/components/data-plate";
import { PageHeader } from "@dco/ui/components/page-header";
import { Card } from "@dco/ui/components/card";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { Button } from "@dco/ui/components/button";
import { Skeleton } from "@dco/ui/components/skeleton";
import { PartnerStatusBadge, PartnerTypeBadge } from "@/components/ui/status-badge";
import { useAdminPartner } from "@/lib/api/hooks";

export default function PartnerDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = use(params);
  const { data: partner, isLoading, error, refetch } = useAdminPartner(id);
  const [editing, setEditing] = useState(false);
  const [saved, setSaved] = useState(false);

  if (isLoading) {
    return (
      <div className="flex flex-col gap-6 [overflow-wrap:anywhere]">
        <Skeleton className="h-8 w-48" />
        <Skeleton className="h-96 max-w-xl rounded-lg" />
      </div>
    );
  }

  if (error || !partner) {
    return (
      <div className="flex flex-col gap-6 [overflow-wrap:anywhere]">
        <PageHeader title="Partner" />
        <Card className="p-6">
          <p className="text-sm text-danger">
            Failed to load partner.{" "}
            <button
              onClick={() => refetch()}
              className="text-gold hover:underline"
            >
              Try again
            </button>
          </p>
        </Card>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-6 [overflow-wrap:anywhere]">
      <PageHeader
        backHref="/partners"
        backLabel="Back to partners"
        title={partner.name}
        status={<PartnerStatusBadge status={partner.status} />}
        actions={
          <Button onClick={() => { setSaved(false); setEditing(true); }}>
            Edit partner
          </Button>
        }
      />

      {saved && (
        <div className="rounded-md bg-success-dim px-4 py-3 text-sm text-success">
          Partner updated.
        </div>
      )}

      <Card>
        <SectionHeading title="Partner details" />
        <DataPlate
          className="p-5"
          fields={[
            { label: "Type", value: <PartnerTypeBadge type={partner.type} /> },
            { label: "Contact email", value: partner.contact_email || "—" },
            { label: "Contact phone", value: partner.contact_phone || "—" },
            { label: "Notes", value: partner.notes || "—" },
          ]}
        />
      </Card>

      {editing && (
        <PartnerDialog
          partner={partner}
          onClose={() => setEditing(false)}
          onSaved={() => { setEditing(false); setSaved(true); }}
        />
      )}
    </div>
  );
}
