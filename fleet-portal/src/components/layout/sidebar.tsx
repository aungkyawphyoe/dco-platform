"use client";

import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useOrgRole } from "@/lib/auth/session-context";
import { FleetNavIcon, type FleetIconName } from "./fleet-nav-icon";

type NavItem = { href: string; label: string; icon: FleetIconName };
type NavGroup = { section: string; items: NavItem[] };

function getNavForRole(role: string | null): NavGroup[] {
  const admin = role === "org_admin";
  const manager = role === "org_manager";
  const mechanic = role === "org_mechanic";
  const canManage = admin || manager;
  const hasDataAccess = canManage || mechanic;

  return [
    {
      section: "Overview",
      items: [
        { href: "/", label: "Dashboard", icon: "overview" },
        ...(canManage ? [{ href: "/analytics", label: "Analytics", icon: "analytics" } as const] : []),
      ],
    },
    {
      section: "Fleet",
      items: [
        { href: "/vehicles", label: "Vehicles", icon: "fleet" },
        { href: "/maintenance-templates", label: "Maintenance Catalog", icon: "catalog" },
        { href: "/assignments", label: "Driver Assignment", icon: "assignments" },
      ],
    },
    {
      section: "Operation",
      items: [
        { href: "/work-orders", label: "Work Orders", icon: "workOrders" },
        { href: "/inspections", label: "Inspections", icon: "inspections" },
        ...(hasDataAccess ? [{ href: "/incidents", label: "Incidents", icon: "incidents" } as const] : []),
        ...(canManage ? [
          { href: "/trips", label: "Trips", icon: "trips" } as const,
          { href: "/routes", label: "Routes", icon: "routes" } as const,
          { href: "/agreements", label: "Agreements", icon: "agreements" } as const,
        ] : []),
      ],
    },
    {
      section: "Submissions",
      items: admin ? [{ href: "/reviews", label: "Submissions Review", icon: "submissions" }] : [],
    },
    {
      section: "Data",
      items: hasDataAccess ? [
        { href: "/reports", label: "Reports", icon: "data" },
        { href: "/transferred", label: "Transfers", icon: "transfers" },
      ] : [],
    },
    {
      section: "Configuration",
      items: [
        ...(hasDataAccess ? [{ href: "/members", label: "Members", icon: "directory" } as const] : []),
        ...(admin ? [
          { href: "/workshops", label: "Workshops", icon: "workshops" } as const,
          { href: "/warranty-templates", label: "Warranty Templates", icon: "warranty" } as const,
          { href: "/organization", label: "Org", icon: "org" } as const,
        ] : []),
        ...(canManage ? [{ href: "/settings", label: "Settings", icon: "configuration" } as const] : []),
      ],
    },
  ] satisfies NavGroup[];
}

export function Sidebar({ collapsed = false, onNavigate }: {
  collapsed?: boolean;
  onNavigate?: () => void;
}) {
  const pathname = usePathname();
  const nav = getNavForRole(useOrgRole()).filter((group) => group.items.length > 0);

  return (
    <>
      <div className="flex h-14 shrink-0 items-center border-b border-line-subtle px-4">
        <Link href="/" onClick={onNavigate} aria-label="AutoX Fleet dashboard"
          className="flex min-w-0 items-center gap-2.5 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus">
          <Image src="/autox-logo.png" alt="" width={32} height={32} className="size-8 shrink-0 rounded-sm bg-white" />
          {!collapsed && <span className="truncate font-display text-lg font-semibold text-ink">AutoX Fleet</span>}
        </Link>
      </div>
      <nav aria-label="Fleet navigation" className="min-h-0 flex-1 overflow-y-auto overscroll-contain px-2.5 py-3">
        {nav.map(({ section, items }) => (
          <div key={section} className={collapsed ? "mb-2 border-b border-line-subtle pb-2 last:border-0" : "mb-4 last:mb-0"}>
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
