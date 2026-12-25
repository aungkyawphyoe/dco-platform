"use client";

import { useRef, useState } from "react";
import { Button } from "@dco/ui/components/button";
import { Modal } from "@dco/ui/components/modal";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import { useCreateUser } from "@/lib/api/hooks";
import { PLAN_OPTIONS, type Plan } from "@/lib/plans";

export function CreateUserDialog({ onClose }: { onClose: () => void }) {
  const form = useRef<HTMLFormElement>(null);
  const create = useCreateUser();

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [displayName, setDisplayName] = useState("");
  const [role, setRole] = useState<"owner" | "admin">("owner");
  const [plan, setPlan] = useState<Plan>("free");
  const [errors, setErrors] = useState<{
    email?: string;
    password?: string;
  }>({});
  const [createdPassword, setCreatedPassword] = useState("");

  function validate() {
    const e: typeof errors = {};
    if (!email.trim()) e.email = "Email is required.";
    if (!/\S+@\S+\.\S+/.test(email)) e.email = "Invalid email format.";
    if (!password) e.password = "Password is required.";
    if (password.length < 8) e.password = "Password must be at least 8 characters.";
    setErrors(e);
    return Object.keys(e).length === 0;
  }

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (create.isPending || !validate()) return;

    create.mutate(
      {
        email: email.trim().toLowerCase(),
        temporary_password: password,
        display_name: displayName || undefined,
        role,
        plan,
      },
      {
        onSuccess: () => {
          setCreatedPassword(password);
        },
      },
    );
  }

  if (createdPassword) {
    return (
      <Modal
        key="created"
        open
        onClose={onClose}
        title="User created"
        footer={<div className="flex justify-end"><Button size="sm" onClick={onClose}>Done</Button></div>}
      >
        <div className="flex flex-col gap-3 [overflow-wrap:anywhere]">
          <p>
            Account created for <strong>{email}</strong>.
          </p>
          <p>
            Share this temporary password with the user. They will need to
            change it on first login.
          </p>
          <div className="rounded-md bg-field p-3 font-mono text-sm text-ink">
            {createdPassword}
          </div>
          <p className="text-xs text-ink-caption">
            Copy this password now. It will not be shown again.
          </p>
        </div>
      </Modal>
    );
  }

  return (
    <Modal
      open
      title="Create user"
      onClose={() => { if (!create.isPending) onClose(); }}
      confirmLabel="Create user"
      loading={create.isPending}
      workingLabel="Creating…"
      onSubmit={() => form.current?.requestSubmit()}
    >
      <form ref={form} onSubmit={handleSubmit} className="flex flex-col gap-4 p-1">
        <Input
          label="Email"
          type="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          error={errors.email}
          placeholder="user@example.com"
          maxLength={254}
          required
        />

        <Input
          label="Temporary password"
          type="password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          error={errors.password}
          placeholder="Min 8 characters"
          minLength={8}
          required
        />

        <Input
          label="Display name"
          value={displayName}
          onChange={(e) => setDisplayName(e.target.value)}
          placeholder="Optional"
          maxLength={50}
        />

        <Select
          label="Role"
          placeholder="Owner (default)"
          options={[
            { value: "owner", label: "Owner" },
            { value: "admin", label: "Admin" },
          ]}
          value={role}
          onChange={(v) => setRole(v as "owner" | "admin")}
        />

        <Select
          label="Plan"
          placeholder="Free (default)"
          options={[...PLAN_OPTIONS]}
          value={plan}
          onChange={(v) => setPlan(v as Plan)}
        />

        {create.isError && (
          <p role="alert" className="text-sm text-danger">
            {(create.error as Error)?.message ?? "Failed to create user."}
          </p>
        )}
        <button type="submit" hidden />
      </form>
    </Modal>
  );
}
