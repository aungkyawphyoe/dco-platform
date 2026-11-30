"use client";

import { useParams, useRouter } from "next/navigation";
import { useState } from "react";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { DataPlate } from "@dco/ui/components/data-plate";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Input } from "@dco/ui/components/input";
import { Modal } from "@dco/ui/components/modal";
import { PageHeader } from "@dco/ui/components/page-header";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { Select } from "@dco/ui/components/select";
import { Skeleton } from "@dco/ui/components/skeleton";
import { apiPost, apiPut } from "@/lib/api/client";
import { useMembers, useUpdateMember } from "@/lib/api/hooks";
import type { paths } from "@/lib/api/schema";
import { orgRoleLabel } from "@/lib/api/types";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

const roleOptions = ["org_manager", "org_mechanic", "org_driver"].map((value) => ({
  value,
  label: orgRoleLabel[value],
}));
const licenseLabels = {
  expired: "Expired",
  expiring_soon: "Expires within 30 days",
  valid: "Valid",
};
type ResetPasswordResult = paths["/organizations/{id}/members/{userId}/reset-password"]["post"]["responses"][200]["content"]["application/json"];

export default function MemberDetailPage() {
  const { id } = useParams<{ id: string }>();
  const router = useRouter();
  const orgId = useOrgId();
  const role = useOrgRole();
  const { data, isLoading, isError, refetch } = useMembers(orgId);
  const updateMember = useUpdateMember(orgId);
  const [dialog, setDialog] = useState<"license" | "reset" | "remove" | null>(null);
  const [expiry, setExpiry] = useState("");
  const [number, setNumber] = useState("");
  const [temporaryPassword, setTemporaryPassword] = useState("");
  const [pending, setPending] = useState(false);
  const [error, setError] = useState("");

  const member = data?.items.find((entry) => entry.user_id === id);
  if (!orgId || isLoading) return <Skeleton className="h-28 w-full" />;
  if (!member) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title="Member details" backHref="/members" backLabel="Members" />
        <Card>
          <EmptyState title={isError ? "Could not load member details" : "Member not found"} />
        </Card>
      </div>
    );
  }

  const active = member.status === "active";
  const canManage = role === "org_admin" && member.role !== "org_admin";
  const canEditLicense = active && (role === "org_admin" || role === "org_manager");
  const basePath = `/organizations/${orgId}/members/${id}`;

  function closeDialog() {
    if (pending) return;
    setDialog(null);
    setTemporaryPassword("");
    setError("");
  }

  async function run(action: () => Promise<unknown>, fallback: string) {
    setError("");
    setPending(true);
    try {
      await action();
    } catch (err) {
      setError(err instanceof Error ? err.message : fallback);
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        backHref="/members"
        backLabel="Members"
        title={member.display_name || member.email || "Member details"}
        meta={member.display_name ? member.email : undefined}
        status={<Badge tone={active ? "success" : "neutral"}>{active ? "Active" : "Inactive"}</Badge>}
      />
      {!dialog && error && <p role="alert" className="text-sm text-danger">{error}</p>}

      <Card>
        <SectionHeading title="Organization access" />
        <div className="flex flex-wrap items-end gap-x-8 gap-y-4 p-5">
          {canManage ? (
            <Select
              className="w-full sm:w-56"
              label="Role"
              options={roleOptions.filter((option) => option.value !== "org_driver" || member.role === "org_driver")}
              value={member.role}
              disabled={pending}
              onChange={(nextRole) => void run(
                () => updateMember.mutateAsync({ userId: id, role: nextRole }),
                "Could not change this member’s role.",
              )}
            />
          ) : <DataPlate className="" fields={[{ label: "Role", value: orgRoleLabel[member.role] ?? member.role }]} />}
          {member.role === "org_manager" && (
            <label className="flex min-h-11 items-center gap-2 text-sm text-ink">
              <input
                type="checkbox"
                checked={Boolean(member.can_complete_handover)}
                disabled={!canManage || pending}
                onChange={(event) => {
                  const allowed = event.target.checked;
                  void run(
                    () => updateMember.mutateAsync({ userId: id, can_complete_handover: allowed }),
                    "Could not update handover permission.",
                  );
                }}
              />
              Can complete handovers
            </label>
          )}
        </div>
      </Card>

      {member.role === "org_driver" && (
        <Card>
          <SectionHeading title="Driving license">
            {canEditLicense && (
              <Button size="sm" variant="secondary" disabled={pending} onClick={() => {
                setExpiry(member.license_expiry_date ?? "");
                setNumber("");
                setError("");
                setDialog("license");
              }}>Edit license</Button>
            )}
          </SectionHeading>
          <DataPlate className="px-5 py-4" fields={[
            { label: "Status", value: member.license_status ? licenseLabels[member.license_status] : "Missing credentials" },
            { label: "Expires", value: member.license_expiry_date ?? "—" },
          ]} />
        </Card>
      )}

      {canManage && (
        <Card>
          <SectionHeading title="Account management" />
          <div className="flex flex-wrap gap-3 p-5">
            {active && <Button variant="secondary" disabled={pending} onClick={() => {
              setError("");
              setDialog("reset");
            }}>Reset password</Button>}
            <Button variant="destructive" disabled={pending} onClick={() => {
              setError("");
              setDialog("remove");
            }}>Remove member</Button>
          </div>
        </Card>
      )}

      <Modal open={dialog === "license"} onClose={closeDialog} title="Edit driving license" confirmLabel="Save" loading={pending}
        onConfirm={() => void run(async () => {
          const licenseNumber = number.trim();
          if (!expiry || (licenseNumber && !/^[A-Za-z0-9]{1,50}$/.test(licenseNumber))) {
            throw new Error("Enter a date. Use only letters and numbers for the license number.");
          }
          await apiPut(`${basePath}/license`, {
            license_expiry_date: expiry,
            ...(licenseNumber ? { license_number: licenseNumber } : {}),
          });
          await refetch();
          setDialog(null);
        }, "Could not save credentials.")}>
        <div className="flex flex-col gap-3">
          <Input label="Driving license number" value={number} maxLength={50} hint="Leave blank to keep the existing number." onChange={(event) => setNumber(event.target.value)} />
          <Input label="Driving license expiry date" type="date" value={expiry} onChange={(event) => setExpiry(event.target.value)} />
          {error && <p role="alert" className="text-danger">{error}</p>}
        </div>
      </Modal>

      <Modal open={dialog === "reset"} onClose={closeDialog}
        title={temporaryPassword ? "Temporary password" : "Reset password"}
        confirmLabel="Reset password" loading={pending}
        footer={temporaryPassword ? <div className="flex justify-end"><Button onClick={closeDialog}>Done</Button></div> : undefined}
        onConfirm={() => void run(async () => {
          const result = await apiPost<ResetPasswordResult>(`${basePath}/reset-password`);
          setTemporaryPassword(result.temporary_password);
        }, "Could not reset this member’s password.")}>
        <div className="flex flex-col gap-3">
          {temporaryPassword ? (
            <>
              <p>Copy this password now and share it securely with {member.display_name || member.email || "the member"}.</p>
              <Input label="Temporary password" readOnly value={temporaryPassword} onFocus={(event) => event.target.select()} />
            </>
          ) : <p>This signs the member out and creates a temporary password. They must change it at their next sign-in.</p>}
          {error && <p role="alert" className="text-danger">{error}</p>}
        </div>
      </Modal>

      <Modal open={dialog === "remove"} onClose={closeDialog} title="Remove member" confirmLabel="Remove member" destructive loading={pending}
        onConfirm={() => void run(async () => {
          await updateMember.mutateAsync({ userId: id, remove: true });
          router.replace("/members");
        }, "Could not remove this member.")}>
        <p>{member.display_name || member.email || "This member"} will lose access to the organization.</p>
        {error && <p role="alert" className="mt-3 text-danger">{error}</p>}
      </Modal>
    </div>
  );
}
