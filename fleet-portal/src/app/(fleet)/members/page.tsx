"use client";

import Link from "next/link";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { Modal } from "@dco/ui/components/modal";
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
import { orgRoleLabel } from "@/lib/api/types";
import { useOrgId, useOrgRole, useSession } from "@/lib/auth/session-context";

const assignableRoles = [
  { value: "org_manager", label: "Manager" },
  { value: "org_mechanic", label: "Mechanic" },
  { value: "org_driver", label: "Driver" },
];

export default function MembersPage() {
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
  const [error, setError] = useState<string | null>(null);
  const [inviteResult, setInviteResult] = useState<string | null>(null);
  const [provisioned, setProvisioned] = useState<{ email: string; password: string } | null>(null);

  async function onInvite() {
    setError(null);
    setInviteResult(null);
    setProvisioned(null);
    const trimmedPassword = password.trim();
    if (trimmedPassword && trimmedPassword.length < 8) {
      setError("Temporary password must be at least 8 characters.");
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
        setInviteResult("Member added.");
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : "Add member failed");
    }
  }

  const members = data?.items ?? [];
  const countByRole = (target: string) => members.filter((m) => m.role === target).length;

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="members"
        title="Members"
        meta={members.length ? `${members.length} people in this organization` : undefined}
        actions={isAdmin ? <Button onClick={() => setShowInvite(true)}>Add member</Button> : null}
      />

      {inviteResult ? (
        <Card className="p-4 text-sm text-success">{inviteResult}</Card>
      ) : null}

      <InstrumentBand>
        <div className="grid grid-cols-2 gap-4 p-5 sm:grid-cols-4">
          <Stat label="Admins" value={countByRole("org_admin").toLocaleString()} />
          <Stat label="Managers" value={countByRole("org_manager").toLocaleString()} />
          <Stat label="Mechanics" value={countByRole("org_mechanic").toLocaleString()} />
          <Stat label="Drivers" value={countByRole("org_driver").toLocaleString()} />
        </div>
      </InstrumentBand>

      <Card>
        <SectionHeading title="Team" count={members.length} />
        {isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={4} cols={4} />
          </div>
        ) : isError ? (
          <p role="alert" className="p-5 text-sm text-danger">Could not load members.</p>
        ) : members.length === 0 ? (
          <EmptyState title="No members" description="Invite your organization team." />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>Member</TableHeadCell>
                <TableHeadCell>Status</TableHeadCell>
                <TableHeadCell>Role</TableHeadCell>
                <TableHeadCell>Handover</TableHeadCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {members.map((member) => (
                <TableRow key={member.user_id}>
                  <TableCell>
                    <p className="text-ink">
                      <Link href={`/members/${member.user_id}`} className="text-focus hover:underline">
                        {member.display_name || member.email || "Member details"}
                      </Link>
                      {member.user_id === user?.id ? (
                        <span className="ml-2 text-xs text-ink-caption">You</span>
                      ) : null}
                    </p>
                    {member.display_name && <p className="text-xs text-ink-caption">{member.email}</p>}
                  </TableCell>
                  <TableCell>
                    <Badge tone={member.status === "active" ? "success" : "neutral"}>
                      {member.status === "active" ? "Active" : "Inactive"}
                    </Badge>
                  </TableCell>
                  <TableCell>{orgRoleLabel[member.role] ?? member.role}</TableCell>
                  <TableCell>
                    {member.role === "org_manager"
                      ? member.can_complete_handover ? "Completion granted" : "Prepare only"
                      : "—"}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      <Modal
        open={showInvite}
        onClose={() => {
          setShowInvite(false);
          setError(null);
          setPassword("");
        }}
        title="Add member"
        confirmLabel="Add member"
        loading={invite.isPending}
        onSubmit={() => void onInvite()}
      >
        <div className="flex flex-col gap-3">
          <Input
            label="Email"
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
          <Select
            label="Role"
            options={assignableRoles}
            value={memberRole}
            onChange={setMemberRole}
          />
          <Input
            label="Temporary password (optional)"
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Leave blank to auto-generate"
            minLength={8}
            maxLength={128}
            hint="Use a new email for a dedicated organization account. The temporary password is shown once; no email is sent."
          />
          {error ? (
            <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
          ) : null}
        </div>
      </Modal>

      <Modal
        open={provisioned !== null}
        onClose={() => setProvisioned(null)}
        title="Member added"
        confirmLabel="Done"
        onConfirm={() => setProvisioned(null)}
      >
        <div className="flex flex-col gap-3">
          <p>
            Account created for <strong>{provisioned?.email}</strong>.
          </p>
          <p>
            Share this temporary password with the member. No email is sent. They must change it on
            first sign-in.
          </p>
          <div className="break-all rounded-md bg-field p-3 font-mono text-sm text-ink">
            {provisioned?.password}
          </div>
          <p className="text-xs text-ink-caption">
            Copy this password now. It will not be shown again.
          </p>
        </div>
      </Modal>
    </div>
  );
}
