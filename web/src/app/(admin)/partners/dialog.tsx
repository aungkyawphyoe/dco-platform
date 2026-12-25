"use client";

import { useRef, useState } from "react";
import { Modal } from "@dco/ui/components/modal";
import { Input } from "@dco/ui/components/input";
import { Select } from "@dco/ui/components/select";
import type { components } from "@/lib/api/schema";
import { useCreatePartner, useUpdatePartner } from "@/lib/api/hooks";

type Partner = components["schemas"]["Partner"];

export function PartnerDialog({ partner, onClose, onSaved }: {
  partner?: Partner;
  onClose: () => void;
  onSaved?: () => void;
}) {
  const form = useRef<HTMLFormElement>(null);
  const create = useCreatePartner();
  const update = useUpdatePartner();
  const mutation = partner ? update : create;

  const [name, setName] = useState(partner?.name ?? "");
  const [type, setType] = useState<"workshop" | "insurer" | "">(partner?.type ?? "");
  const [status, setStatus] = useState<string>(partner?.status ?? "");
  const [contactEmail, setContactEmail] = useState(partner?.contact_email ?? "");
  const [contactPhone, setContactPhone] = useState(partner?.contact_phone ?? "");
  const [notes, setNotes] = useState(partner?.notes ?? "");
  const [errors, setErrors] = useState<{ name?: string; type?: string }>({});

  function validate() {
    const e: typeof errors = {};
    if (!name.trim()) e.name = "Name is required.";
    if (!type) e.type = "Type is required.";
    setErrors(e);
    return Object.keys(e).length === 0;
  }

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (mutation.isPending || !validate()) return;

    const body: components["schemas"]["PartnerWrite"] = {
      name: name.trim(),
      type: type as Partner["type"],
      status: (status || undefined) as Partner["status"] | undefined,
      contact_email: contactEmail || undefined,
      contact_phone: contactPhone || undefined,
      notes: notes || undefined,
    };
    if (partner) {
      update.mutate({ ...body, id: partner.id }, { onSuccess: onSaved ?? onClose });
    } else {
      create.mutate(body, { onSuccess: onClose });
    }
  }

  return (
    <Modal
      open
      title={partner ? "Edit partner" : "Add partner"}
      onClose={() => { if (!mutation.isPending) onClose(); }}
      confirmLabel={partner ? "Save changes" : "Add partner"}
      loading={mutation.isPending}
      workingLabel="Saving…"
      onSubmit={() => form.current?.requestSubmit()}
    >
      <form ref={form} onSubmit={handleSubmit} className="flex flex-col gap-4 p-1">
        <Input
          label="Name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          error={errors.name}
          placeholder="e.g. Acme Workshop"
          maxLength={120}
          required
        />

        <Select
          label="Type"
          placeholder="Select type..."
          options={[
            { value: "workshop", label: "Workshop" },
            { value: "insurer", label: "Insurer" },
          ]}
          value={type}
          onChange={(v) => setType(v as "workshop" | "insurer")}
        />
        {errors.type && (
          <p className="text-xs text-danger">{errors.type}</p>
        )}

        <Select
          label="Status"
          placeholder="Draft (default)"
          options={[
            { value: "draft", label: "Draft" },
            { value: "pending_verification", label: "Pending verification" },
            { value: "verified", label: "Verified" },
            { value: "rejected", label: "Rejected" },
          ]}
          value={status}
          onChange={setStatus}
        />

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
        />

        <Input
          label="Notes"
          value={notes}
          onChange={(e) => setNotes(e.target.value)}
          placeholder="optional"
        />

        {mutation.isError && (
          <p role="alert" className="text-sm text-danger">
            {(mutation.error as Error)?.message ?? "Failed to save partner."}
          </p>
        )}
        <button type="submit" hidden />
      </form>
    </Modal>
  );
}
