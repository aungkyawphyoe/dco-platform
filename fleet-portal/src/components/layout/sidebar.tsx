"use client";

import { useUnifiedInbox } from "@/app/providers";
import type { Dictionary } from "@/i18n/types";
import { useFleetCopy } from "@/i18n/context";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useOrgRole } from "@/lib/auth/session-context";
import { FleetNavIcon, type FleetIconName } from "./fleet-nav-icon";

type NavItem = { href: string; label: string; icon: FleetIconName };
type NavGroup = { section: string; items: NavItem[] };

function getNavForRole(role: string | null, copy: Dictionary["sidebar"], unifiedInbox: boolean): NavGroup[] {
  const admin = role === "org_admin";
  const manager = role === "org_manager";
  const mechanic = role === "org_mechanic";
  const canManage = admin || manager;
  const hasDataAccess = canManage || mechanic;

  return [
    {
      section: copy.overview,
      items: [
        { href: "/", label: copy.dashboard, icon: "overview" },
        ...(canManage ? [{ href: "/analytics", label: copy.analytics, icon: "analytics" } as const] : []),
      ],
    },
    {
      section: copy.fleet,
      items: [
        { href: "/vehicles", label: copy.vehicles, icon: "fleet" },
        { href: "/maintenance-templates", label: copy.maintenanceCatalog, icon: "catalog" },
        { href: "/assignments", label: copy.driverAssignment, icon: "assignments" },
      ],
    },
    {
      section: copy.operation,
      items: [
        { href: "/work-orders", label: copy.workOrders, icon: "workOrders" },
        { href: "/inspections", label: copy.inspections, icon: "inspections" },
        ...(!unifiedInbox && hasDataAccess ? [{ href: "/incidents", label: copy.incidents, icon: "incidents" } as const] : []),
        ...(canManage ? [
          { href: "/trips", label: copy.trips, icon: "trips" } as const,
          { href: "/routes", label: copy.routes, icon: "routes" } as const,
          { href: "/agreements", label: copy.agreements, icon: "agreements" } as const,
        ] : []),
      ],
    },
    {
      section: copy.submissions,
      items: admin ? [{ href: "/reviews", label: copy.submissionsReview, icon: "submissions" }] : [],
    },
    {
      section: copy.data,
      items: hasDataAccess ? [
        { href: "/reports", label: copy.reports, icon: "data" },
        { href: "/transferred", label: copy.transfers, icon: "transfers" },
        ...(admin ? [{ href: "/audit-log", label: copy.auditLog, icon: "audit" } as const] : []),
      ] : [],
    },
    {
      section: copy.configuration,
      items: [
        ...(hasDataAccess ? [{ href: "/members", label: copy.members, icon: "directory" } as const] : []),
        ...(admin ? [
          { href: "/workshops", label: copy.workshops, icon: "workshops" } as const,
          { href: "/warranty-templates", label: copy.warrantyTemplates, icon: "warranty" } as const,
          { href: "/organization", label: copy.org, icon: "org" } as const,
        ] : []),
        ...(canManage ? [{ href: "/settings", label: copy.settings, icon: "configuration" } as const] : []),
      ],
    },
  ] satisfies NavGroup[];
}

export function Sidebar({ collapsed = false, onNavigate }: {
  collapsed?: boolean;
  onNavigate?: () => void;
}) {
  const copy = useFleetCopy("sidebar");
  const pathname = usePathname();
  const nav = getNavForRole(useOrgRole(), copy, useUnifiedInbox()).filter((group) => group.items.length > 0);

  return (
    <>
      <div className="flex h-14 shrink-0 items-center border-b border-line-subtle px-4">
        <Link href="/" onClick={onNavigate} aria-label={copy.autoxFleetDashboard}
          className="flex min-w-0 items-center gap-2.5 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus">
          <Image src="/autox-logo.png" alt="" width={32} height={32} className="size-8 shrink-0 rounded-sm bg-white" />
          {!collapsed && <span className="truncate font-display text-lg font-semibold text-ink">AutoX Fleet</span>}
        </Link>
      </div>
      <nav aria-label={copy.fleetNavigation} className="min-h-0 flex-1 overflow-y-auto overscroll-contain px-2.5 py-3">
        {nav.map(({ section, items }) => (
          <div key={items[0].href} className={collapsed ? "mb-2 border-b border-line-subtle pb-2 last:border-0" : "mb-4 last:mb-0"}>
            <h2 className={collapsed ? "sr-only" : "px-2.5 pb-1.5 text-xs font-medium text-ink-caption"}>{section}</h2>
            <ul className="space-y-0.5" aria-label={section}>
              {items.map((item) => {
                const active = pathname === item.href || (item.href !== "/" && pathname.startsWith(`${item.href}/`));
                return (
                  <li key={item.href}>
                    <Link href={item.href} onClick={onNavigate} aria-current={active ? "page" : undefined}
                      title={collapsed ? item.label : undefined}
                      className={`flex min-h-9 items-center gap-2.5 rounded-md border-s-2 text-sm transition-colors focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus ${collapsed ? "justify-center pe-0.5" : "px-2"} ${active ? "border-gold bg-card font-semibold text-gold" : "border-transparent text-ink-muted hover:bg-card hover:text-ink"}`}>
                      <FleetNavIcon name={item.icon} className="size-[18px] shrink-0" />
                      <span className={collapsed ? "sr-only" : "min-w-0"}>{item.label}</span>
                    </Link>
                  </li>
                );
              })}
            </ul>
          </div>
        ))}
      </nav>
    </>
  );
}
