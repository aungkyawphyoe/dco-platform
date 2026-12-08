"use client";

import { useTheme } from "../lib/theme-context";
import type { ThemeMode } from "../lib/theme";

function SunIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" className="size-3.5" aria-hidden="true">
      <circle cx="12" cy="12" r="4" />
      <path d="M12 2v2m0 16v2M4.93 4.93l1.41 1.41m11.32 11.32 1.41 1.41M2 12h2m16 0h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41" />
    </svg>
  );
}

function MoonIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="size-3.5" aria-hidden="true">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </svg>
  );
}

function SystemIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="size-3.5" aria-hidden="true">
      <rect x="2" y="3" width="20" height="14" rx="2" />
      <path d="M8 21h8m-4-4v4" />
    </svg>
  );
}

const options: { value: ThemeMode; label: string; icon: React.ReactNode }[] = [
  { value: "light", label: "Light", icon: <SunIcon /> },
  { value: "dark", label: "Dark", icon: <MoonIcon /> },
  { value: "system", label: "System", icon: <SystemIcon /> },
];

export function ThemeToggle({ className = "", labels }: {
  className?: string;
  labels?: { group: string; options: Record<ThemeMode, { label: string; title: string }> };
}) {
  const { mode, setMode } = useTheme();

  return (
    <div
      role="group"
      aria-label={labels?.group ?? "Theme"}
      className={`inline-flex items-center gap-0.5 rounded-md border border-line-subtle bg-card p-0.5 ${className}`}
    >
      {options.map((option) => {
        const active = mode === option.value;
        return (
          <button
            key={option.value}
            type="button"
            aria-pressed={active}
            title={labels?.options[option.value].title ?? `${option.label} theme`}
            onClick={() => setMode(option.value)}
            className={`rounded-sm p-1.5 transition-colors duration-150 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-focus ${
              active ? "bg-skeleton text-ink" : "text-ink-faint hover:text-ink"
            }`}
          >
            {option.icon}
            <span className="sr-only">{labels?.options[option.value].label ?? option.label}</span>
          </button>
        );
      })}
    </div>
  );
}

const cycleOrder: ThemeMode[] = ["light", "dark", "system"];

export function ThemeCycleButton({ className = "" }: { className?: string }) {
  const { mode, setMode } = useTheme();
  const current = options.find((option) => option.value === mode) ?? options[2];

  function cycle() {
    const next = cycleOrder[(cycleOrder.indexOf(mode) + 1) % cycleOrder.length];
    setMode(next);
  }

  return (
    <button
      type="button"
      onClick={cycle}
      title={`${current.label} theme, click to change`}
      className={`inline-flex size-9 items-center justify-center rounded-md text-ink-caption transition-colors duration-150 hover:bg-card hover:text-ink focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-focus ${className}`}
    >
      {current.icon}
      <span className="sr-only">Switch theme</span>
    </button>
  );
}
