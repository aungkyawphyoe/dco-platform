"use client";

import { useFleetCopy } from "@/i18n/context";
import { SubscriptionNotice } from "@/components/billing/subscription-notice";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { lookupLabel } from "@/i18n/format";
import { useSession } from "@/lib/auth/session-context";
import { Badge } from "@dco/ui/components/badge";
import { Card } from "@dco/ui/components/card";
import { DataPlate } from "@dco/ui/components/data-plate";
import { SectionHeading } from "@dco/ui/components/section-heading";

export default function OrganizationPage() {
  const copy = useFleetCopy("organization");
  const roles = useFleetCopy("roles");
  const organization = useSession().org?.organization;

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="organization" title={copy.organization}
        description={copy.fleetProfileAndSubscription} />
      {organization && <SubscriptionNotice id={organization.id} />}
      <Card className="flex flex-col">
        <SectionHeading title={copy.organization}>
          <Badge tone="info">{organization?.status ?? "—"}</Badge>
        </SectionHeading>
        <div className="p-5">
          <DataPlate
            className=""
            fields={[
              { label: copy.name, value: organization?.name ?? "—" },
              { label: copy.type, value: organization?.type ?? "—" },
              { label: copy.plan, value: organization?.plan ?? "—" },
              { label: copy.contactEmail, value: organization?.contact_email ?? "—" },
              { label: copy.contactPhone, value: organization?.contact_phone ?? "—" },
              {
                label: copy.yourRole,
                value: lookupLabel(roles, organization?.role ?? "") ?? organization?.role ?? "—",
              },
            ]}
          />
          <p className="mt-5 text-xs text-ink-caption">
            {copy.contactAutoxAdministrationToUpdateOrganizationDetails}
          </p>
        </div>
      </Card>
    </div>
  );
}
