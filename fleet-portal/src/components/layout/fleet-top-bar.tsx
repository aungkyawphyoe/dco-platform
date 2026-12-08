"use client";

import { useFleetCopy } from "@/i18n/context";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { ThemeToggle } from "@dco/ui/components/theme-toggle";
import { IconSignOut } from "@dco/ui/nav-icons";
import { lookupLabel } from "@/i18n/format";
import { useSession } from "@/lib/auth/session-context";
import { LanguageToggle } from "./language-toggle";
import { FleetNavIcon } from "./fleet-nav-icon";

const controlClass = "min-h-9 shrink-0 items-center justify-center gap-2 rounded-md px-2.5 text-sm font-medium text-ink hover:bg-panel focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus";
const panelClass = "absolute end-0 top-full z-30 mt-2 rounded-lg border border-line-subtle bg-card shadow-lg";

export function FleetTopBar({ collapsed, onToggleSidebar, onOpenNavigation }: {
  collapsed: boolean;
  onToggleSidebar: () => void;
  onOpenNavigation: () => void;
}) {
  const copy = useFleetCopy("fleetTopBar");
  const roles = useFleetCopy("roles");
  const common = useFleetCopy("common");
  const { user, org, signOut } = useSession();
  const router = useRouter();
  const [open, setOpen] = useState<"appearance" | "account" | null>(null);
  const [signingOut, setSigningOut] = useState(false);
  const controls = useRef<HTMLDivElement>(null);
  const appearanceButton = useRef<HTMLButtonElement>(null);
  const accountButton = useRef<HTMLButtonElement>(null);
  const organization = org?.organization;
  const name = user?.display_name?.trim();
  const email = user?.email ?? "";
  const initials = name
    ? name.split(/\s+/).slice(0, 2).map((part) => Array.from(part)[0]).join("").toUpperCase()
    : Array.from(email)[0]?.toUpperCase() ?? "?";

  useEffect(() => {
    if (!open) return;
    function onOutside(event: PointerEvent) {
      if (event.target instanceof Node && !controls.current?.contains(event.target)) setOpen(null);
    }
    function onEscape(event: KeyboardEvent) {
      if (event.key !== "Escape") return;
      event.preventDefault();
      setOpen(null);
      (open === "appearance" ? appearanceButton : accountButton).current?.focus();
    }
    document.addEventListener("pointerdown", onOutside);
    document.addEventListener("keydown", onEscape);
    return () => {
      document.removeEventListener("pointerdown", onOutside);
      document.removeEventListener("keydown", onEscape);
    };
  }, [open]);

  async function onSignOut() {
    setSigningOut(true);
    await signOut();
    router.replace("/login");
  }

  return (
    <header className="relative z-20 flex h-14 shrink-0 items-center gap-2 border-b border-line-subtle bg-card px-3 sm:px-5">
      <button type="button" onClick={onOpenNavigation} aria-haspopup="dialog" aria-controls="fleet-mobile-navigation"
        aria-label={copy.openNavigation} className={`${controlClass} inline-flex md:hidden`}>
        <FleetNavIcon name="sidebar" />
      </button>
      <button type="button" onClick={onToggleSidebar} aria-expanded={!collapsed} aria-controls="fleet-desktop-sidebar"
        aria-label={collapsed ? copy.expandSidebar : copy.collapseSidebar}
        title={collapsed ? copy.expandSidebar : copy.collapseSidebar} className={`${controlClass} hidden md:inline-flex`}>
        <FleetNavIcon name="sidebar" />
      </button>
      <span className="min-w-0 flex-1 truncate border-s border-line-subtle ps-3 text-sm font-medium text-ink-caption">
        {organization?.name ?? "AutoX Fleet"}
      </span>
      <LanguageToggle />
      <div ref={controls} className="flex shrink-0 items-center gap-1 sm:gap-2">
        <div className="relative">
          <button ref={appearanceButton} type="button" aria-label={copy.appearance} aria-expanded={open === "appearance"}
            aria-controls={open === "appearance" ? "fleet-appearance" : undefined} onClick={() => setOpen(open === "appearance" ? null : "appearance")}
            title={copy.appearance} className={`${controlClass} inline-flex`}>
            <FleetNavIcon name="appearance" />
            <span className="hidden sm:inline">{copy.appearance}</span>
          </button>
          {open === "appearance" && (
            <section id="fleet-appearance" aria-label={copy.appearanceControls} className={`${panelClass} w-40 p-3`}>
              <h2 className="mb-2 text-xs font-medium text-ink-caption">{copy.appearance}</h2>
              <ThemeToggle className="w-full justify-between" labels={{
                group: common.theme,
                options: {
                  light: { label: common.light, title: common.lightTheme },
                  dark: { label: common.dark, title: common.darkTheme },
                  system: { label: common.system, title: common.systemTheme },
                },
              }} />
            </section>
          )}
        </div>
        <div className="relative">
          <button ref={accountButton} type="button" aria-label={copy.userAccount} aria-expanded={open === "account"}
            aria-controls={open === "account" ? "fleet-account" : undefined} onClick={() => setOpen(open === "account" ? null : "account")}
            className={`${controlClass} inline-flex border border-line-subtle ps-1.5 pe-2`}>
            <span aria-hidden="true" className="flex size-6 shrink-0 items-center justify-center rounded-full bg-skeleton text-[11px] font-semibold text-gold">
              {initials}
            </span>
            <span className="hidden max-w-36 truncate lg:inline">{name || copy.account}</span>
            <FleetNavIcon name="chevron" className="size-3.5" />
          </button>
          {open === "account" && (
            <section id="fleet-account" aria-label={copy.accountDetails}
              className={`${panelClass} w-64 max-w-[calc(100vw-1.5rem)]`}>
              <div className="space-y-1 border-b border-line-subtle p-4">
                <h2 className="text-xs font-medium text-ink-caption">{copy.userAccount}</h2>
                {name && <p className="break-words text-sm font-semibold text-ink">{name}</p>}
                {email && <p className="break-all text-sm text-ink-muted">{email}</p>}
                {organization && <p className="break-words text-xs text-ink-caption">
                  {organization.name} · {lookupLabel(roles, organization.role) ?? organization.role}
                </p>}
              </div>
              <div className="p-2">
                <button type="button" disabled={signingOut} onClick={() => void onSignOut()}
                  className="flex min-h-9 w-full items-center gap-2 rounded-md px-2 text-start text-sm font-medium text-danger hover:bg-btn-destructive-hover focus-visible:outline-2 focus-visible:outline-focus disabled:opacity-50">
                  <IconSignOut className="size-[18px] shrink-0" />
                  {signingOut ? copy.signingOut : copy.signOut}
                </button>
              </div>
            </section>
          )}
        </div>
      </div>
    </header>
  );
}
