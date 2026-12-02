import type { ReactNode } from "react";
import { SiteNav } from "@/components/layout/site-nav";
import { SiteFooter } from "@/components/layout/site-footer";
import { getSiteCopy } from "@/i18n/dictionary";

export default async function MarketingLayout({ children }: { children: ReactNode }) {
  const { locale, d } = await getSiteCopy();

  return <>
    <SiteNav locale={locale} labels={d.nav} language={d.language} theme={d.theme} />
    <main id="main" tabIndex={-1} className="site-frame flex-1">{children}</main>
    <SiteFooter labels={d.footer} navLabels={d.nav.links} />
  </>;
}
