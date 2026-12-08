"use client";

import { formatMessage } from "@/i18n/format";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import Link from "next/link";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { FleetModal } from "@/components/layout/fleet-modal";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { InstrumentBand } from "@dco/ui/components/instrument-band";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { Stat } from "@dco/ui/components/stat";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeadCell,
  TableRow,
} from "@dco/ui/components/table";
import { useInviteMember, useMembers } from "@/lib/api/hooks";
import { lookupLabel } from "@/i18n/format";
import { useOrgId, useOrgRole, useSession } from "@/lib/auth/session-context";


export default function MembersPage() {
  const copy = useFleetCopy("members");
  const roles = useFleetCopy("roles");
  const assignableRoles = (["org_manager", "org_mechanic", "org_driver"] as const)
    .map(value => ({ value, label: roles[value] }));
  const orgId = useOrgId();
  const role = useOrgRole();
  const { user } = useSession();
  const isAdmin = role === "org_admin";

  const { data, isLoading, isError } = useMembers(orgId);
  const invite = useInviteMember(orgId);
  const [showInvite, setShowInvite] = useState(false);
  const [email, setEmail] = useState("");
  const [memberRole, setMemberRole] = useState("org_driver");
  const [password, setPassword] = useState("");
  const [error, setError] = useFleetMessageState("members", null);
  const [inviteResult, setInviteResult] = useFleetMessageState("members", null);
  const [provisioned, setProvisioned] = useState<{ email: string; password: string } | null>(null);

  async function onInvite() {
    setError(null);
    setInviteResult(null);
    setProvisioned(null);
    const trimmedPassword = password.trim();
    if (trimmedPassword && trimmedPassword.length < 8) {
      setError({ key: "temporaryPasswordMustBeAtLeast8Characters" });
      return;
    }
    try {
      const created = await invite.mutateAsync({
        email: email.trim(),
        role: memberRole,
        ...(trimmedPassword ? { temporary_password: trimmedPassword } : {}),
      });
      setShowInvite(false);
      setEmail("");
      setPassword("");
      if (created.account_created && created.temporary_password) {
        setProvisioned({ email: created.email, password: created.temporary_password });
      } else {
        setInviteResult({ key: "memberAdded2" });
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "addMemberFailed" });
    }
  }

  const members = data?.items ?? [];
  const countByRole = (target: string) => members.filter((m) => m.role === target).length;

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="members"
        title={copy.members}
        meta={members.length ? formatMessage(copy.peopleInThisOrganization, { length: String(members.length) }) : undefined}
        actions={isAdmin ? <Button onClick={() => setShowInvite(true)}>{copy.addMember}</Button> : null}
      />

      {inviteResult ? (
        <Card className="p-4 text-sm text-success">{inviteResult}</Card>
      ) : null}

      <InstrumentBand>
        <div className="grid grid-cols-2 gap-4 p-5 sm:grid-cols-4">
          <Stat label={copy.admins} value={countByRole("org_admin").toLocaleString()} />
          <Stat label={copy.managers} value={countByRole("org_manager").toLocaleString()} />
          <Stat label={copy.mechanics} value={countByRole("org_mechanic").toLocaleString()} />
          <Stat label={copy.drivers} value={countByRole("org_driver").toLocaleString()} />
        </div>
      </InstrumentBand>

      <Card>
        <SectionHeading title={copy.team} count={members.length} />
        {isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={4} cols={4} />
          </div>
        ) : isError ? (
          <p role="alert" className="p-5 text-sm text-danger">{copy.couldNotLoadMembers}</p>
        ) : members.length === 0 ? (
          <EmptyState title={copy.noMembers} description={copy.inviteYourOrganizationTeam} />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>{copy.member}</TableHeadCell>
                <TableHeadCell>{copy.status}</TableHeadCell>
                <TableHeadCell>{copy.role}</TableHeadCell>
                <TableHeadCell>{copy.handover}</TableHeadCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {members.map((member) => (
                <TableRow key={member.user_id}>
                  <TableCell>
                    <p className="text-ink">
                      <Link href={`/members/${member.user_id}`} className="text-focus hover:underline">
                        {member.display_name || member.email || copy.memberDetails}
                      </Link>
                      {member.user_id === user?.id ? (
                        <span className="ml-2 text-xs text-ink-caption">{copy.you}</span>
                      ) : null}
                    </p>
                    {member.display_name && <p className="text-xs text-ink-caption">{member.email}</p>}
                  </TableCell>
                  <TableCell>
                    <Badge tone={member.status === "active" ? "success" : "neutral"}>
                      {member.status === "active" ? copy.active : copy.inactive}
                    </Badge>
                  </TableCell>
                  <TableCell>{lookupLabel(roles, member.role) ?? member.role}</TableCell>
                  <TableCell>
                    {member.role === "org_manager"
                      ? member.can_complete_handover ? copy.completionGranted : copy.prepareOnly
                      : "—"}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      <FleetModal
        open={showInvite}
        onClose={() => {
          setShowInvite(false);
          setError(null);
          setPassword("");
        }}
        title={copy.addMember}
        confirmLabel={copy.addMember}
        loading={invite.isPending}
        onSubmit={() => void onInvite()}
      >
        <div className="flex flex-col gap-3">
          <Input
            label={copy.email}
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
          <Select
            label={copy.role}
            options={assignableRoles}
            value={memberRole}
            onChange={setMemberRole}
          />
          <Input
            label={copy.temporaryPasswordOptional}
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder={copy.leaveBlankToAutoGenerate}
            minLength={8}
            maxLength={128}
            hint={copy.useANewEmailForADedicatedOrganization}
          />
          {error ? (
            <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
          ) : null}
        </div>
      </FleetModal>

      <FleetModal
        open={provisioned !== null}
        onClose={() => setProvisioned(null)}
        title={copy.memberAdded}
        confirmLabel={copy.done}
        onConfirm={() => setProvisioned(null)}
      >
        <div className="flex flex-col gap-3">
          <p>
            {copy.accountCreatedFor}{" "}<strong>{provisioned?.email}</strong>.
          </p>
          <p>
            {copy.shareThisTemporaryPasswordWithTheMemberNo}
          </p>
          <div className="break-all rounded-md bg-field p-3 font-mono text-sm text-ink">
            {provisioned?.password}
          </div>
          <p className="text-xs text-ink-caption">
            {copy.copyThisPasswordNowItWillNotBe}
          </p>
        </div>
      </FleetModal>
    </div>
  );
}
