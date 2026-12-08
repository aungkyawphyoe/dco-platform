"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useState, type ComponentProps } from "react";
import { SessionProvider } from "@/lib/auth/session-context";
import { ThemeProvider } from "@dco/ui/lib/theme-context";
import { FleetLocaleProvider } from "@/i18n/context";

export function Providers({ children, copy }: {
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
          <FleetLocaleProvider value={copy}>{children}</FleetLocaleProvider>
        </SessionProvider>
      </ThemeProvider>
    </QueryClientProvider>
  );
}
