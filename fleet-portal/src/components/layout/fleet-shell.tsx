"use client";

import { useFleetCopy } from "@/i18n/context";
import { useEffect, useRef, useState } from "react";
import { FleetNavIcon } from "./fleet-nav-icon";
import { FleetTopBar } from "./fleet-top-bar";
import { Sidebar } from "./sidebar";

const STORAGE_KEY = "dco.fleet.sidebar.collapsed";

export function FleetShell({ children }: { children: React.ReactNode }) {
  const copy = useFleetCopy("fleetShell");
  const [collapsed, setCollapsed] = useState(false);
  const mobileNavigation = useRef<HTMLDialogElement>(null);

  useEffect(() => {
    try {
      setCollapsed(window.localStorage.getItem(STORAGE_KEY) === "1");
    } catch {
      // Leave the sidebar expanded if storage is unavailable.
    }
    const desktop = window.matchMedia("(min-width: 768px)");
    function onResize(event: MediaQueryListEvent) {
      if (event.matches) mobileNavigation.current?.close();
    }
    desktop.addEventListener("change", onResize);
    return () => desktop.removeEventListener("change", onResize);
  }, []);

  function toggleSidebar() {
    const next = !collapsed;
    setCollapsed(next);
    try {
      window.localStorage.setItem(STORAGE_KEY, next ? "1" : "0");
    } catch {
      // The current session still uses the selected state.
    }
  }

  function closeNavigation() {
    mobileNavigation.current?.close();
  }

  return (
    <div className="flex h-dvh overflow-hidden">
      <aside id="fleet-desktop-sidebar" className={`hidden shrink-0 flex-col border-e border-line-subtle bg-panel md:flex ${collapsed ? "w-16" : "w-60"}`}>
        <Sidebar collapsed={collapsed} />
      </aside>
      <div className="flex min-w-0 flex-1 flex-col">
        <FleetTopBar collapsed={collapsed} onToggleSidebar={toggleSidebar}
          onOpenNavigation={() => mobileNavigation.current?.showModal()} />
        <main className="min-h-0 min-w-0 flex-1 overflow-y-auto p-4 md:p-8">
          {children}
        </main>
      </div>
      <dialog id="fleet-mobile-navigation" aria-label={copy.fleetMenu} ref={mobileNavigation}
        className="fixed inset-y-0 start-0 m-0 h-dvh max-h-none w-[min(18rem,90vw)] max-w-none border-0 bg-panel p-0 text-ink backdrop:bg-overlay"
        onClick={(event) => { if (event.target === event.currentTarget) closeNavigation(); }}>
        <div className="relative flex h-full flex-col border-e border-line-subtle">
          <button type="button" onClick={closeNavigation} aria-label={copy.closeNavigation} autoFocus
            className="absolute end-2 top-2.5 flex size-9 items-center justify-center rounded-md text-ink-muted hover:bg-card focus-visible:outline-2 focus-visible:outline-focus">
            <FleetNavIcon name="close" />
          </button>
          <Sidebar onNavigate={closeNavigation} />
        </div>
      </dialog>
    </div>
  );
}
