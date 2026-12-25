"use client";

import { useRef, useState } from "react";
import { Modal } from "@dco/ui/components/modal";
import { useRouter } from "next/navigation";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import type { components } from "@/lib/api/schema";
import { useCreateOrganization, useUpdateOrganization } from "@/lib/api/hooks";

const ORGANIZATION_TYPES = [
  { value: "showroom", label: "Showroom" },
  { value: "dealership", label: "Dealership" },
  { value: "taxi_fleet", label: "Taxi fleet" },
  { value: "rental", label: "Rental" },
  { value: "commercial", label: "Commercial" },
  { value: "logistics", label: "Logistics" },
] as const;

type OrganizationType = (typeof ORGANIZATION_TYPES)[number]["value"];

export function CreateOrganizationDialog({ onClose }: { onClose: () => void }) {
  const form = useRef<HTMLFormElement>(null);
  const router = useRouter();
  const create = useCreateOrganization();

  const [name, setName] = useState("");
  const [type, setType] = useState<OrganizationType | "">("");
  const [adminEmail, setAdminEmail] = useState("");
  const [adminPassword, setAdminPassword] = useState("");
  const [contactEmail, setContactEmail] = useState("");
  const [contactPhone, setContactPhone] = useState("");
  const [errors, setErrors] = useState<{
    name?: string;
    type?: string;
    adminEmail?: string;
    adminPassword?: string;
  }>({});

  function validate() {
    const e: typeof errors = {};
    if (!name.trim()) e.name = "Name is required.";
    else if (name.trim().length > 200) e.name = "Name must be 200 characters or fewer.";
    if (!type) e.type = "Type is required.";
    if (!adminEmail.trim()) {
      e.adminEmail = "Org Admin email is required.";
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(adminEmail.trim())) {
      e.adminEmail = "Enter a valid email address.";
    }
    // Password is only required if no account exists — server validates this
    if (adminPassword && adminPassword.length < 8) {
      e.adminPassword = "Temporary password must be at least 8 characters.";
    }
    setErrors(e);
    return Object.keys(e).length === 0;
  }

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (create.isPending || !validate()) return;

    create.mutate(
      {
        name: name.trim(),
        type: type as OrganizationType,
        admin_email: adminEmail.trim(),
        admin_password: adminPassword || undefined,
        contact_email: contactEmail.trim() || undefined,
        contact_phone: contactPhone.trim() || undefined,
      },
      {
        onSuccess: (data) => router.push(`/organizations/${data.id}`),
      },
    );
  }

  return (
    <Modal
      open
      title="New organization"
      onClose={() => { if (!create.isPending) onClose(); }}
      confirmLabel="Create organization"
      loading={create.isPending}
      workingLabel="Creating…"
      onSubmit={() => form.current?.requestSubmit()}
    >
      <form ref={form} onSubmit={handleSubmit} className="flex flex-col gap-4 p-1">
        <Input
          label="Name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          error={errors.name}
          placeholder="e.g. Acme Motors"
          maxLength={200}
          required
        />

        <Select
          label="Type"
          placeholder="Select type..."
          options={ORGANIZATION_TYPES.map((option) => ({ ...option }))}
          value={type}
          onChange={(v) => setType(v as OrganizationType)}
        />
        {errors.type && (
          <p className="text-xs text-danger">{errors.type}</p>
        )}

        <Input
          label="Org Admin email"
          type="email"
          value={adminEmail}
          onChange={(e) => setAdminEmail(e.target.value)}
          error={errors.adminEmail}
          placeholder="owner@example.com"
          maxLength={254}
          required
        />
        <p className="text-xs text-ink-caption">
          The organization starts as <strong>pending</strong>. This email is
          linked as Org Admin — a new account is created if none exists. Activate
          the organization to grant Fleet access.
        </p>

        <Input
          label="Temporary password (optional)"
          type="password"
          value={adminPassword}
          onChange={(e) => setAdminPassword(e.target.value)}
          error={errors.adminPassword}
          placeholder="Required when no account exists"
          minLength={8}
        />
        <p className="text-xs text-ink-caption">
          If no account exists for this email, an Org Admin account is created
          with this temporary password (must be changed on first login) — no
          invitation email is sent. If an account already exists, leave this
          blank to link it; a supplied password is rejected.
        </p>

        <Input
          label="Contact email"
          type="email"
          value={contactEmail}
          onChange={(e) => setContactEmail(e.target.value)}
          placeholder="optional"
        />

        <Input
          label="Contact phone"
          type="tel"
          value={contactPhone}
          onChange={(e) => setContactPhone(e.target.value)}
          placeholder="optional"
          maxLength={20}
        />

        {create.isError && (
          <p role="alert" className="text-sm text-danger">
            {(create.error as Error)?.message ?? "Failed to create organization."}
          </p>
        )}
        <button type="submit" hidden />
      </form>
    </Modal>
  );
}

export function EditOrganizationDialog({ organization, onClose, onSaved }: {
  organization: components["schemas"]["AdminOrganizationDetail"];
  onClose: () => void;
  onSaved: () => void;
}) {
  const form = useRef<HTMLFormElement>(null);
  const update = useUpdateOrganization();
  const [name, setName] = useState(organization.name);
  const [type, setType] = useState<OrganizationType | "">(organization.type);
  const [contactEmail, setContactEmail] = useState(organization.contact_email ?? "");
  const [contactPhone, setContactPhone] = useState(organization.contact_phone ?? "");
  const [nameError, setNameError] = useState<string>();

  function handleSave(e: React.FormEvent) {
    e.preventDefault();
    if (update.isPending) return;
    if (!name.trim()) {
      setNameError("Name is required.");
      return;
    }
    setNameError(undefined);

    update.mutate(
      {
        id: organization.id,
        name: name.trim(),
        type: (type || undefined) as OrganizationType | undefined,
        contact_email: contactEmail.trim() || null,
        contact_phone: contactPhone.trim() || null,
      },
      { onSuccess: onSaved },
    );
  }

  return (
    <Modal
      open
      title="Edit organization"
      onClose={() => { if (!update.isPending) onClose(); }}
      confirmLabel="Save changes"
      loading={update.isPending}
      workingLabel="Saving…"
      onSubmit={() => form.current?.requestSubmit()}
    >
      <form ref={form} onSubmit={handleSave} className="flex flex-col gap-4 p-1">
        <Input
          label="Name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          error={nameError}
          maxLength={200}
          required
        />
        <Select
          label="Type"
          placeholder="Select type..."
          options={ORGANIZATION_TYPES.map((option) => ({ ...option }))}
          value={type}
          onChange={(v) => setType(v as OrganizationType)}
        />
        <Input
          label="Contact email"
          type="email"
          value={contactEmail}
          onChange={(e) => setContactEmail(e.target.value)}
        />
        <Input
          label="Contact phone"
          type="tel"
          value={contactPhone}
          onChange={(e) => setContactPhone(e.target.value)}
          maxLength={20}
        />
        {update.isError && (
          <p className="text-sm text-danger">
            {(update.error as Error)?.message ?? "Failed to update organization."}
          </p>
        )}
        <button type="submit" hidden />
      </form>
    </Modal>
  );
}
