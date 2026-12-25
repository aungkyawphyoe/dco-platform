"use client";
import { Subscriptions } from "@/components/billing/subscriptions";

import { HistoryNavigation } from "@/components/billing/history-navigation";
import { EditOrganizationDialog } from "../dialog";
import { use, useState } from "react";
import { PageHeader } from "@dco/ui/components/page-header";
import { Card } from "@dco/ui/components/card";
import { Button } from "@dco/ui/components/button";
import { Modal } from "@dco/ui/components/modal";
import { Skeleton } from "@dco/ui/components/skeleton";
import { OrganizationStatusBadge, OrganizationTypeBadge } from "@/components/ui/status-badge";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { DataPlate } from "@dco/ui/components/data-plate";
import {
  useAdminOrganization,
  useResendOrganizationInvite,
  useUpdateOrganizationStatus,
} from "@/lib/api/hooks";

type PendingAction = "activate" | "suspend" | "archive" | "invite";

const dateFormat = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
});

export default function OrganizationDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = use(params);
  const { data: organization, isLoading, error, refetch } = useAdminOrganization(id);
  const changeStatus = useUpdateOrganizationStatus();
  const resendInvite = useResendOrganizationInvite();

  const [section, setSection] = useState("overview");
  const [editing, setEditing] = useState(false);
  const [saved, setSaved] = useState(false);
  const [banner, setBanner] = useState<string | null>(null);
  const [actionError, setActionError] = useState<string | null>(null);
  const [pendingAction, setPendingAction] = useState<PendingAction | null>(null);

  if (isLoading) {
    return (
      <div className="flex flex-col gap-6">
        <Skeleton className="h-8 w-48" />
        <Skeleton className="h-96 max-w-xl rounded-lg" />
      </div>
    );
  }

  if (error || !organization) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title="Organization" />
        <Card className="p-6">
          <p className="text-sm text-danger">
            Failed to load organization.{" "}
            <button onClick={() => refetch()} className="text-gold hover:underline">
              Try again
            </button>
          </p>
        </Card>
      </div>
    );
  }

  const status = organization.status;
  const isArchived = status === "archived";

  function confirmAction() {
    if (!pendingAction) return;
    setActionError(null);

    if (pendingAction === "invite") {
      resendInvite.mutate(id, {
        onSuccess: () => {
          setBanner("Organization invitation resent to the Org Admin.");
          setPendingAction(null);
        },
        onError: (err) => setActionError((err as Error)?.message ?? "Failed to resend invitation."),
      });
      return;
    }

    const nextStatus =
      pendingAction === "activate"
        ? "active"
        : pendingAction === "suspend"
          ? "suspended"
          : "archived";

    changeStatus.mutate(
      { id, status: nextStatus },
      {
        onSuccess: (data) => {
          if (data.activation_email_sent) {
            setBanner("Organization activated. Activation email sent to the Org Admin.");
          } else if (nextStatus === "archived") {
            setBanner("Organization archived. Members and organization vehicles were removed.");
          } else {
            setBanner(`Organization is now ${nextStatus}.`);
          }
          setPendingAction(null);
        },
        onError: (err) =>
          setActionError((err as Error)?.message ?? "Failed to update status."),
      },
    );
  }

  const actionBusy = changeStatus.isPending || resendInvite.isPending;

  const actionModal: Record<
    PendingAction,
    { title: string; confirmLabel: string; body: string; destructive?: boolean }
  > = {
    activate: {
      title: "Activate organization",
      confirmLabel: "Activate",
      body: `Fleet access is granted to all members of “${organization.name}”, and the Org Admin receives an activation email.`,
    },
    suspend: {
      title: "Suspend organization",
      confirmLabel: "Suspend",
      body: `Fleet access is removed for all members of “${organization.name}”. Personal app access is unaffected.`,
    },
    archive: {
      title: "Archive organization",
      confirmLabel: "Archive",
      destructive: true,
      body: `Archiving “${organization.name}” permanently removes its members and organization vehicles. This cannot be undone.`,
    },
    invite: {
      title: "Resend Org Admin invitation",
      confirmLabel: "Resend",
      body: `Sends the organization invitation email to ${organization.admin_email ?? "the Org Admin"} again.`,
    },
  };

  return (
    <div className="flex flex-col gap-6 [overflow-wrap:anywhere]">
      <PageHeader
        backHref="/organizations"
        backLabel="Back to organizations"
        title={organization.name}
        status={<OrganizationStatusBadge status={status} />}
        meta="Organization details and fleet access"
      />

      {saved && (
        <div className="rounded-md bg-success-dim px-4 py-3 text-sm text-success">
          Organization details updated.
        </div>
      )}
      {banner && (
        <div className="rounded-md bg-success-dim px-4 py-3 text-sm text-success">
          {banner}
        </div>
      )}
      {actionError && (
        <div className="rounded-md bg-danger-dim px-4 py-3 text-sm text-danger">
          {actionError}
        </div>
      )}

      <HistoryNavigation
        label="Organization sections"
        value={section}
        onChange={setSection}
        options={[
          { value: "overview", label: "Overview" },
          { value: "subscriptions", label: "Subscriptions" },
        ]}
      />
      <div hidden={section !== "subscriptions"}>
        <Subscriptions key={id} kind="organization" id={id} />
      </div>
      <div hidden={section !== "overview"}>
        <div className="grid items-start gap-6 lg:grid-cols-2">
          <Card>
            <SectionHeading title="Details">
              {!isArchived && (
                <Button size="sm" variant="secondary" onClick={() => { setSaved(false); setEditing(true); }}>
                  Edit organization
                </Button>
              )}
            </SectionHeading>
            <DataPlate
              className="p-5"
              fields={[
                { label: "Name", value: organization.name },
                { label: "Type", value: <OrganizationTypeBadge type={organization.type} /> },
                { label: "Contact email", value: organization.contact_email || "—" },
                { label: "Contact phone", value: organization.contact_phone || "—" },
              ]}
            />
          </Card>
          <Card className="flex flex-col">
            <SectionHeading title="Status and access" />
            <div className="p-5">
              <DataPlate
                className=""
                fields={[
                  {
                    label: "Status",
                    value: <OrganizationStatusBadge status={status} />,
                    mono: false,
                  },
                  { label: "Plan", value: organization.plan },
                  { label: "Org Admin", value: organization.admin_email ?? "—" },
                  { label: "Members", value: organization.member_count, mono: true },
                  ...(organization.completed_trip_count == null ? [] : [{
                    label: "Completed trips", value: organization.completed_trip_count, mono: true,
                  }]),
                  ...(organization.completed_route_count == null ? [] : [{
                    label: "Completed routes", value: organization.completed_route_count, mono: true,
                  }]),
                  {
                    label: "Created",
                    value: dateFormat.format(new Date(organization.created_at)),
                    mono: true,
                  },
                  {
                    label: "Activated",
                    value: organization.activated_at
                      ? dateFormat.format(new Date(organization.activated_at))
                      : "—",
                    mono: true,
                  },
                ]}
              />
            </div>
          </Card>

          <Card className="lg:col-span-2">
            <SectionHeading title="Actions" />
            {isArchived ? (
              <p className="p-5 text-sm text-ink-caption">
                This organization is archived. No actions are available.
              </p>
            ) : (
              <div className="flex flex-wrap gap-3 p-5">
                {(status === "pending" || status === "suspended") && (
                  <Button size="sm" onClick={() => setPendingAction("activate")}>
                    Activate
                  </Button>
                )}
                {status === "active" && (
                  <Button
                    variant="secondary"
                    size="sm"
                    onClick={() => setPendingAction("suspend")}
                  >
                    Suspend
                  </Button>
                )}
                <Button
                  variant="secondary"
                  size="sm"
                  onClick={() => setPendingAction("invite")}
                >
                  Resend invite
                </Button>
                <Button
                  variant="destructive"
                  size="sm"
                  onClick={() => setPendingAction("archive")}
                >
                  Archive
                </Button>
              </div>
            )}
          </Card>
        </div>
      </div>

      {pendingAction && (
        <Modal
          open
          onClose={() => {
            setPendingAction(null);
            setActionError(null);
          }}
          title={actionModal[pendingAction].title}
          confirmLabel={actionModal[pendingAction].confirmLabel}
          destructive={actionModal[pendingAction].destructive}
          loading={actionBusy}
          onSubmit={confirmAction}
        >
          <div className="flex flex-col gap-2">
            <p>{actionModal[pendingAction].body}</p>
            {actionError && (
              <p className="text-sm text-danger">{actionError}</p>
            )}
          </div>
        </Modal>
      )}
      {editing && !isArchived && (
        <EditOrganizationDialog
          organization={organization}
          onClose={() => setEditing(false)}
          onSaved={() => { setEditing(false); setSaved(true); }}
        />
      )}
    </div>
  );
}
