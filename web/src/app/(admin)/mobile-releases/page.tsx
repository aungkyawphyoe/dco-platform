"use client";

import { useState } from "react";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { Input } from "@dco/ui/components/input";
import { Modal } from "@dco/ui/components/modal";
import { SectionHeading } from "@dco/ui/components/section-heading";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { AdminGuideHeader } from "@/components/layout/admin-guide-header";
import { useMobileReleases, useSetMobileRelease } from "@/lib/api/hooks";
import type { components } from "@/lib/api/schema";

type MobileRelease = components["schemas"]["MobileRelease"];
const platformNames = { android: "Android", ios: "iOS" };

export default function MobileReleasesPage() {
  const { data, error, refetch } = useMobileReleases();

  return (
    <div className="flex flex-col gap-6">
      <AdminGuideHeader guide="mobileReleases" title="Mobile Releases"
        description="Set the latest store release for each platform. Older installations show Update in the sidebar." />
      {error ? (
        <div role="alert" className="flex items-center gap-3 text-sm text-danger">
          Could not load mobile releases.
          <Button size="sm" variant="secondary" onClick={() => refetch()}>Retry</Button>
        </div>
      ) : !data ? <SkeletonTable rows={2} cols={2} /> : (
        <div className="grid gap-5 lg:grid-cols-2">
          {(["android", "ios"] as const).map(platform => (
            <ReleaseEditor key={platform} platform={platform} release={data.items.find(item => item.platform === platform)} />
          ))}
        </div>
      )}
    </div>
  );
}

function ReleaseEditor({ platform, release }: { platform: MobileRelease["platform"]; release?: MobileRelease }) {
  const name = platformNames[platform];
  const awaitingLink = platform === "ios" && release && !release.app_store_url;
  const mutation = useSetMobileRelease(platform);
  const [confirmClear, setConfirmClear] = useState(false);

  function save(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fields = new FormData(event.currentTarget);
    mutation.mutate({
      version: String(fields.get("version")),
      build_number: Number(fields.get("build_number")),
      ...(platform === "ios" ? { app_store_url: String(fields.get("app_store_url")).trim() || null } : {}),
    });
  }

  return (
    <Card>
      <SectionHeading title={name}>
        <Badge tone={release && !awaitingLink ? "success" : "neutral"}>
          {release ? `v${release.version} · Build ${release.build_number}` : "Not configured"}
          {awaitingLink && " · Update hidden"}
        </Badge>
      </SectionHeading>
      <form aria-label={`${name} release`} key={JSON.stringify(release)} onSubmit={save}
        onChange={() => mutation.reset()} className="flex flex-col gap-4 p-5">
        <fieldset disabled={mutation.isPending} className="flex min-w-0 flex-col gap-4">
          <Input label="Version" name="version" placeholder="1.0.0" required
            pattern="[0-9]{1,9}\.[0-9]{1,9}\.[0-9]{1,9}" title="Enter a version like 1.0.0"
            defaultValue={release?.version} />
          <Input label="Build number" name="build_number" type="number" min={1} max={2147483647}
            required defaultValue={release?.build_number} />
          {platform === "ios" && (
            <Input label="App Store URL (optional)" name="app_store_url" type="url" maxLength={2048}
              pattern="https://apps\.apple\.com/(?:[a-z]{2}/)?app/(?:[^\/]+/)?id[0-9]+/?(?:\?.*)?"
              placeholder="https://apps.apple.com/app/id1234567890" defaultValue={release?.app_store_url ?? ""}
              title="Enter an apps.apple.com link to the AutoX listing"
              hint="Leave blank while Apple reviews the app. Update stays hidden on iOS until you save the listing URL." />
          )}
          <div className="flex flex-wrap gap-3">
            <Button type="submit">Save release</Button>
            {release && <Button type="button" variant="destructive" onClick={() => setConfirmClear(true)}>Clear release</Button>}
          </div>
        </fieldset>
        {mutation.error && <p className="text-sm text-danger" role="alert">{mutation.error.message}</p>}
        {mutation.isSuccess && <p className="text-sm text-ink-caption" role="status">
          {release ? "Release saved." : "Release cleared."}
        </p>}
      </form>
      <Modal open={confirmClear} onClose={() => setConfirmClear(false)} title={`Clear ${name} release?`}
        confirmLabel="Clear release" destructive loading={mutation.isPending}
        onSubmit={() => mutation.mutate(null, { onSettled: () => setConfirmClear(false) })}>
        <p>The Update button will disappear on {name} devices after their next successful check.</p>
      </Modal>
    </Card>
  );
}
