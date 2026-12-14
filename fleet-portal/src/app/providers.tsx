"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { createContext, useContext, useState, type ComponentProps } from "react";
import { SessionProvider } from "@/lib/auth/session-context";
import { ThemeProvider } from "@dco/ui/lib/theme-context";
import { FleetLocaleProvider } from "@/i18n/context";

const UnifiedInbox = createContext(true);
export function useUnifiedInbox() {
  return useContext(UnifiedInbox);
}

export function Providers({ children, copy, unifiedInbox }: {
  unifiedInbox: boolean;
  children: React.ReactNode;
  copy: ComponentProps<typeof FleetLocaleProvider>["value"];
}) {
  const [queryClient] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: { staleTime: 30_000, retry: 1, refetchOnWindowFocus: false },
        },
      }),
  );

  return (
    <QueryClientProvider client={queryClient}>
      <ThemeProvider>
        <SessionProvider>
          <UnifiedInbox.Provider value={unifiedInbox}>
            <FleetLocaleProvider value={copy}>{children}</FleetLocaleProvider>
          </UnifiedInbox.Provider>
        </SessionProvider>
      </ThemeProvider>
    </QueryClientProvider>
  );
}
