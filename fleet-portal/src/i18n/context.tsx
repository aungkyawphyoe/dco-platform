"use client";

import { createContext, useContext, type ReactNode } from "react";
import type { Locale } from "./locales";
import type { Dictionary } from "./types";

type FleetCopy = { locale: Locale; dictionary: Dictionary };

const LocaleContext = createContext<FleetCopy | null>(null);

export function FleetLocaleProvider({ value, children }: { value: FleetCopy; children: ReactNode }) {
  return <LocaleContext.Provider value={value}>{children}</LocaleContext.Provider>;
}

export function useFleetLocale() {
  const value = useContext(LocaleContext);
  if (!value) throw new Error("FleetLocaleProvider is required");
  return value;
}

export function useFleetCopy<Section extends keyof Dictionary>(section: Section): Dictionary[Section] {
  return useFleetLocale().dictionary[section];
}
