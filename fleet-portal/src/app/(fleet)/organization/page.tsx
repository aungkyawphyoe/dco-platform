"use client";

import { SubscriptionNotice } from "@/components/billing/subscription-notice";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { orgRoleLabel } from "@/lib/api/types";
import { useSession } from "@/lib/auth/session-context";
import { Badge } from "@dco/ui/components/badge";
import { Card } from "@dco/ui/components/card";
import { DataPlate } from "@dco/ui/components/data-plate";
import { SectionHeading } from "@dco/ui/components/section-heading";

export default function OrganizationPage() {
  const organization = useSession().org?.organization;

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="organization" title="Organization"
        description="Fleet profile and subscription" />
      {organization && <SubscriptionNotice id={organization.id} />}
      <Card className="flex flex-col">
        <SectionHeading title="Organization">
          <Badge tone="info">{organization?.status ?? "—"}</Badge>
        </SectionHeading>
        <div className="p-5">
          <DataPlate
            className=""
            fields={[
              { label: "Name", value: organization?.name ?? "—" },
              { label: "Type", value: organization?.type ?? "—" },
              { label: "Plan", value: organization?.plan ?? "—" },
              { label: "Contact email", value: organization?.contact_email ?? "—" },
              { label: "Contact phone", value: organization?.contact_phone ?? "—" },
              {
                label: "Your role",
                value: orgRoleLabel[organization?.role ?? ""] ?? organization?.role ?? "—",
              },
            ]}
          />
          <p className="mt-5 text-xs text-ink-caption">
            Contact AutoX administration to update organization details.
          </p>
        </div>
      </Card>
    </div>
  );
}
