"use client";
import { useFleetCopy } from "@/i18n/context";
import { CurrencySettings } from "@/components/currency/currency-settings";

import { useRouter, useSelectedLayoutSegment } from "next/navigation";
import { useEffect } from "react";
import { FleetShell } from "@/components/layout/fleet-shell";
import { useSession, useOrgRole } from "@/lib/auth/session-context";
import { Card } from "@dco/ui/components/card";

export default function FleetLayout({ children }: { children: React.ReactNode }) {
  const copy = useFleetCopy("fleetLayout");
  const { ready, user, org, passwordChangeRequired } = useSession();
  const role = useOrgRole();
  const router = useRouter();
  const segment = useSelectedLayoutSegment();
  const showCurrencySetup = segment !== "settings" && segment !== "incidents" && segment !== "agreements";

  useEffect(() => {
    if (ready && !user) router.replace("/login");
  }, [ready, user, router]);

  useEffect(() => {
    if (ready && user && passwordChangeRequired) router.replace("/change-password");
  }, [ready, user, passwordChangeRequired, router]);

  if (!ready || !user) {
    return (
      <div className="flex min-h-screen items-center justify-center">
        <p className="text-sm text-ink-caption">{copy.restoringSession}</p>
      </div>
    );
  }

  if (passwordChangeRequired) {
    return (
      <div className="flex min-h-screen items-center justify-center">
        <p className="text-sm text-ink-caption">{copy.redirectingToPasswordChange}</p>
      </div>
    );
  }

  if (ready && user && org && !org.fleet_access) {
    return (
      <div className="flex min-h-screen items-center justify-center p-6">
        <div className="max-w-md rounded-lg border border-line-subtle bg-card p-6 text-center">
          <p className="font-display text-lg font-semibold text-ink">
            {copy.fleetAccessRequired}
          </p>
          <p className="mt-2 text-sm text-ink-caption">
            {copy.yourAccountIsNotAMemberOfAn}
          </p>
        </div>
      </div>
    );
  }

  if (role === "org_driver") {
    return (
      <div className="flex min-h-screen items-center justify-center p-6">
        <Card className="max-w-md p-6 text-center">
          <p className="font-display text-lg font-semibold text-ink">
            {copy.driversDoNotUseTheFleetPortal}
          </p>
          <p className="mt-2 text-sm text-ink-caption">
            {copy.pleaseUseTheAutoxMobileAppForYour}
          </p>
        </Card>
      </div>
    );
  }

  return (
    <FleetShell>
      {showCurrencySetup && <CurrencySettings setupOnly />}
      {children}
    </FleetShell>
  );
}
