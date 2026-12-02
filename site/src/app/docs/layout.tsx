import type { ReactNode } from "react";
import { DocsHeader } from "@/components/docs/docs-header";
import { getSiteCopy } from "@/i18n/dictionary";

export default async function DocsLayout({ children }: { children: ReactNode }) {
  const { locale, d } = await getSiteCopy();

  return (
    <div className="docs">
      <DocsHeader locale={locale} language={d.language} theme={d.theme} />
      <main id="main" tabIndex={-1}>{children}</main>
    </div>
  );
}
