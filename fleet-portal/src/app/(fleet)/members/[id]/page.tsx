"use client";

import { useFleetMessageState, type TextKey } from "@/i18n/message-state";
import type { Dictionary } from "@/i18n/types";
import { useFleetCopy } from "@/i18n/context";
import { useParams, useRouter } from "next/navigation";
import { useState } from "react";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { DataPlate } from "@dco/ui/components/data-plate";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Input } from "@dco/ui/components/input";
import { FleetModal } from "@/components/layout/fleet-modal";
import { PageHeader } from "@dco/ui/components/page-header";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { Select } from "@dco/ui/components/select";
import { Skeleton } from "@dco/ui/components/skeleton";
import { apiPost, apiPut } from "@/lib/api/client";
import { useMembers, useUpdateMember } from "@/lib/api/hooks";
import type { paths } from "@/lib/api/schema";
import { lookupLabel } from "@/i18n/format";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

type ResetPasswordResult = paths["/organizations/{id}/members/{userId}/reset-password"]["post"]["responses"][200]["content"]["application/json"];

export default function MemberDetailPage() {
  const copy = useFleetCopy("memberDetail");
  const roles = useFleetCopy("roles");
  const roleOptions = (["org_manager", "org_mechanic", "org_driver"] as const)
    .map(value => ({ value, label: roles[value] }));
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
  const [error, setError] = useFleetMessageState("memberDetail", "");

  const member = data?.items.find((entry) => entry.user_id === id);
  if (!orgId || isLoading) return <Skeleton className="h-28 w-full" />;
  if (!member) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title={copy.memberDetails} backHref="/members" backLabel={copy.members} />
        <Card>
          <EmptyState title={isError ? copy.couldNotLoadMemberDetails : copy.memberNotFound} />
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

  async function run(action: () => Promise<unknown>, fallback: TextKey<Dictionary["memberDetail"]>) {
    setError("");
    setPending(true);
    try {
      await action();
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: fallback });
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        backHref="/members"
        backLabel={copy.members}
        title={member.display_name || member.email || copy.memberDetails}
        meta={member.display_name ? member.email : undefined}
        status={<Badge tone={active ? "success" : "neutral"}>{active ? copy.active : copy.inactive}</Badge>}
      />
      {!dialog && error && <p role="alert" className="text-sm text-danger">{error}</p>}

      <Card>
        <SectionHeading title={copy.organizationAccess} />
        <div className="flex flex-wrap items-end gap-x-8 gap-y-4 p-5">
          {canManage ? (
            <Select
              className="w-full sm:w-56"
              label={copy.role}
              options={roleOptions.filter((option) => option.value !== "org_driver" || member.role === "org_driver")}
              value={member.role}
              disabled={pending}
              onChange={(nextRole) => void run(
                () => updateMember.mutateAsync({ userId: id, role: nextRole }),
                "couldNotChangeThisMemberSRole",
              )}
            />
          ) : <DataPlate className="" fields={[{ label: copy.role, value: lookupLabel(roles, member.role) ?? member.role }]} />}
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
                    "couldNotUpdateHandoverPermission",
                  );
                }}
              />
              {copy.canCompleteHandovers}
            </label>
          )}
        </div>
      </Card>

      {member.role === "org_driver" && (
        <Card>
          <SectionHeading title={copy.drivingLicense}>
            {canEditLicense && (
              <Button size="sm" variant="secondary" disabled={pending} onClick={() => {
                setExpiry(member.license_expiry_date ?? "");
                setNumber("");
                setError("");
                setDialog("license");
              }}>{copy.editLicense}</Button>
            )}
          </SectionHeading>
          <DataPlate className="px-5 py-4" fields={[
            { label: copy.status, value: member.license_status ? copy.licenseLabels[member.license_status] : copy.missingCredentials },
            { label: copy.expires, value: member.license_expiry_date ?? "—" },
          ]} />
        </Card>
      )}

      {canManage && (
        <Card>
          <SectionHeading title={copy.accountManagement} />
          <div className="flex flex-wrap gap-3 p-5">
            {active && <Button variant="secondary" disabled={pending} onClick={() => {
              setError("");
              setDialog("reset");
            }}>{copy.resetPassword}</Button>}
            <Button variant="destructive" disabled={pending} onClick={() => {
              setError("");
              setDialog("remove");
            }}>{copy.removeMember}</Button>
          </div>
        </Card>
      )}

      <FleetModal open={dialog === "license"} onClose={closeDialog} title={copy.editDrivingLicense} confirmLabel={copy.save} loading={pending}
        onConfirm={() => void run(async () => {
          const licenseNumber = number.trim();
          if (!expiry || (licenseNumber && !/^[A-Za-z0-9]{1,50}$/.test(licenseNumber))) {
            setError({ key: "invalidLicense" });
            return;
          }
          await apiPut(`${basePath}/license`, {
            license_expiry_date: expiry,
            ...(licenseNumber ? { license_number: licenseNumber } : {}),
          });
          await refetch();
          setDialog(null);
        }, "couldNotSaveCredentials")}>
        <div className="flex flex-col gap-3">
          <Input label={copy.drivingLicenseNumber} value={number} maxLength={50} hint={copy.leaveBlankToKeepTheExistingNumber} onChange={(event) => setNumber(event.target.value)} />
          <Input label={copy.drivingLicenseExpiryDate} type="date" value={expiry} onChange={(event) => setExpiry(event.target.value)} />
          {error && <p role="alert" className="text-danger">{error}</p>}
        </div>
      </FleetModal>

      <FleetModal open={dialog === "reset"} onClose={closeDialog}
        title={temporaryPassword ? copy.temporaryPassword : copy.resetPassword}
        confirmLabel={copy.resetPassword} loading={pending}
        footer={temporaryPassword ? <div className="flex justify-end"><Button onClick={closeDialog}>{copy.done}</Button></div> : undefined}
        onConfirm={() => void run(async () => {
          const result = await apiPost<ResetPasswordResult>(`${basePath}/reset-password`);
          setTemporaryPassword(result.temporary_password);
        }, "couldNotResetThisMemberSPassword")}>
        <div className="flex flex-col gap-3">
          {temporaryPassword ? (
            <>
              <p>{copy.copyThisPasswordNowAndShareItSecurely}{" "}{member.display_name || member.email || copy.theMember}.</p>
              <Input label={copy.temporaryPassword} readOnly value={temporaryPassword} onFocus={(event) => event.target.select()} />
            </>
          ) : <p>{copy.thisSignsTheMemberOutAndCreatesA}</p>}
          {error && <p role="alert" className="text-danger">{error}</p>}
        </div>
      </FleetModal>

      <FleetModal open={dialog === "remove"} onClose={closeDialog} title={copy.removeMember} confirmLabel={copy.removeMember} destructive loading={pending}
        onConfirm={() => void run(async () => {
          await updateMember.mutateAsync({ userId: id, remove: true });
          router.replace("/members");
        }, "couldNotRemoveThisMember")}>
        <p>{member.display_name || member.email || copy.thisMember}{" "}{copy.willLoseAccessToTheOrganization}</p>
        {error && <p role="alert" className="mt-3 text-danger">{error}</p>}
      </FleetModal>
    </div>
  );
}
