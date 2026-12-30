"use client";

import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { AdminNavIcon, type AdminIconName } from "./admin-nav-icon";

type NavItem = { href: string; label: string; icon: AdminIconName };
type NavGroup = { section: string; items: NavItem[] };

const nav: NavGroup[] = [
  {
    section: "Overview",
    items: [{ href: "/", label: "Dashboard", icon: "overview" }],
  },
  {
    section: "Directory",
    items: [
      { href: "/users", label: "Users", icon: "directory" },
      { href: "/partners", label: "Partners", icon: "partners" },
      { href: "/organizations", label: "Organizations", icon: "org" },
    ],
  },
  {
    section: "Configuration",
    items: [
      { href: "/catalog", label: "Maintenance Catalog", icon: "catalog" },
      { href: "/mobile-releases", label: "Mobile Releases", icon: "mobile" },
      { href: "/promotions", label: "Promotions", icon: "promotions" },
      { href: "/subscriptions", label: "Subscriptions", icon: "subscriptions" },
      { href: "/pricing", label: "Plans & Pricing", icon: "pricing" },
      { href: "/audit-log", label: "Audit Log", icon: "audit" },
    ],
  },
];

export function Sidebar({ collapsed = false, onNavigate }: {
  collapsed?: boolean;
  onNavigate?: () => void;
}) {
  const pathname = usePathname();

  return (
    <>
      <div className="flex h-14 shrink-0 items-center border-b border-line-subtle px-4">
        <Link href="/" onClick={onNavigate} aria-label="AutoX Admin dashboard"
          className="flex min-w-0 items-center gap-2.5 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus">
          <Image src="/autox-logo.png" alt="" width={32} height={32} className="size-8 shrink-0 rounded-sm bg-white" />
          {!collapsed && <span className="truncate font-display text-lg font-semibold text-ink">AutoX Admin</span>}
        </Link>
      </div>
      <nav aria-label="Admin navigation" className="min-h-0 flex-1 overflow-y-auto overscroll-contain px-2.5 py-3">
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
                      <AdminNavIcon name={item.icon} className="size-[18px] shrink-0" />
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
