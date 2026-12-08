"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import { useState } from "react";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { FleetModal } from "@/components/layout/fleet-modal";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Skeleton } from "@dco/ui/components/skeleton";
import { Stat } from "@dco/ui/components/stat";
import {
  useCreateWarrantyTemplate,
  useDeleteWarrantyTemplate,
  useWarrantyTemplates,
} from "@/lib/api/hooks";
import type { WarrantyTemplate } from "@/lib/api/types";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";

const blankForm = {
  name: "",
  duration_years: 2,
  mileage_limit_km: 60000,
  coverage_categories: "",
  exclusions: "",
  approved_workshop_ids: "",
};

export default function WarrantyTemplatesPage() {
  const copy = useFleetCopy("warrantyTemplates");
  const orgId = useOrgId();
  const role = useOrgRole();
  const isAdmin = role === "org_admin";

  const { data, isLoading } = useWarrantyTemplates(orgId);
  const createTemplate = useCreateWarrantyTemplate(orgId);
  const deleteTemplate = useDeleteWarrantyTemplate(orgId);

  const [showCreate, setShowCreate] = useState(false);
  const [form, setForm] = useState(blankForm);
  const [error, setError] = useFleetMessageState("warrantyTemplates", null);

  async function onCreate() {
    setError(null);
    if (!form.name) {
      setError({ key: "nameIsRequired" });
      return;
    }
    try {
      await createTemplate.mutateAsync({
        name: form.name,
        duration_years: form.duration_years,
        mileage_limit_km: form.mileage_limit_km,
        coverage_categories: form.coverage_categories
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean),
        exclusions: form.exclusions || null,
        approved_workshop_ids: form.approved_workshop_ids
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean),
      });
      setShowCreate(false);
      setForm(blankForm);
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "failedToCreateTemplate" });
    }
  }

  const templates = data?.items ?? [];

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="warrantyTemplates"
        title={copy.warrantyTemplates}
        meta={templates.length ? formatMessage(copy.templates, { length: String(templates.length) }) : undefined}
        description={copy.durationMileageLimitsCoverageAndApprovedWorkshops}
        actions={
          isAdmin ? <Button onClick={() => setShowCreate(true)}>{copy.newTemplate}</Button> : null
        }
      />

      {isLoading ? (
        <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
          <Skeleton className="h-44 w-full" />
          <Skeleton className="h-44 w-full" />
        </div>
      ) : templates.length === 0 ? (
        <Card>
          <EmptyState
            title={copy.noWarrantyTemplates}
            description={copy.createTemplatesToApplyWarrantiesOnVehicleTransfer}
            action={
              isAdmin ? <Button onClick={() => setShowCreate(true)}>{copy.newTemplate}</Button> : null
            }
          />
        </Card>
      ) : (
        <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
          {templates.map((template: WarrantyTemplate) => {
            const workshops = template.approved_workshop_ids?.length ?? 0;
            return (
              <Card key={template.id} className="flex flex-col p-5">
                <div className="flex items-start justify-between gap-3">
                  <h2 className="font-display text-base font-semibold text-ink">
                    {template.name}
                  </h2>
                  {isAdmin ? (
                    <Button
                      size="sm"
                      variant="destructive"
                      onClick={() => void deleteTemplate.mutateAsync(template.id)}
                      disabled={deleteTemplate.isPending}
                    >
                      {copy.delete}
                    </Button>
                  ) : null}
                </div>

                <div className="mt-4 flex flex-wrap gap-x-10 gap-y-4">
                  <Stat label={copy.duration} value={`${template.duration_years} yr`} />
                  <Stat
                    label={copy.mileageLimit}
                    value={`${template.mileage_limit_km.toLocaleString(undefined, { maximumFractionDigits: 0 })} km`}
                  />
                  <Stat
                    label={copy.approvedWorkshops}
                    value={workshops ? workshops.toLocaleString() : copy.none}
                  />
                </div>

                <div className="mt-4 flex flex-1 flex-wrap items-start gap-1">
                  {template.coverage_categories?.length ? (
                    template.coverage_categories.map((category) => (
                      <Badge key={category} tone="neutral">
                        {category}
                      </Badge>
                    ))
                  ) : (
                    <span className="text-xs text-ink-caption">{copy.noCoverageCategoriesListed}</span>
                  )}
                </div>

                {template.exclusions ? (
                  <p className="mt-4 text-xs text-danger">{formatMessage(copy.excludes, { exclusions: String(template.exclusions ?? "") })}</p>
                ) : null}
              </Card>
            );
          })}
        </div>
      )}

      <FleetModal
        open={showCreate}
        onClose={() => setShowCreate(false)}
        title={copy.newWarrantyTemplate}
        confirmLabel={copy.create}
        loading={createTemplate.isPending}
        onSubmit={() => void onCreate()}
      >
        <div className="flex flex-col gap-3">
          <Input
            label={copy.name}
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
          />
          <div className="grid grid-cols-2 gap-3">
            <Input
              label={copy.durationYears}
              type="number"
              min={1}
              max={10}
              value={form.duration_years}
              onChange={(e) => setForm({ ...form, duration_years: Number(e.target.value) })}
            />
            <Input
              label={copy.distanceLimitKm}
              type="number"
              min={1000}
              value={form.mileage_limit_km}
              onChange={(e) => setForm({ ...form, mileage_limit_km: Number(e.target.value) })}
            />
          </div>
          <Input
            label={copy.coverageCategoriesCommaSeparated}
            value={form.coverage_categories}
            onChange={(e) => setForm({ ...form, coverage_categories: e.target.value })}
          />
          <Input
            label={copy.exclusions}
            value={form.exclusions}
            onChange={(e) => setForm({ ...form, exclusions: e.target.value })}
          />
          <Input
            label={copy.approvedWorkshopIdsCommaSeparatedUuids}
            value={form.approved_workshop_ids}
            onChange={(e) => setForm({ ...form, approved_workshop_ids: e.target.value })}
            hint={copy.workshopsMustAlreadyBeApprovedForThisOrganization}
          />
          {error ? (
            <p className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
          ) : null}
        </div>
      </FleetModal>
    </div>
  );
}
