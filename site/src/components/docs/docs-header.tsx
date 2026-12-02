import Image from "next/image";
import Link from "next/link";
import { guides, articleHref } from "@/content/docs/catalog";
import { docsLabels } from "@/content/docs/labels";
import type { Locale } from "@/i18n/locales";
import type { Dictionary } from "@/i18n/types";
import { LanguageToggle } from "@/components/layout/language-toggle";
import { ThemeToggle } from "@/components/layout/theme-toggle";
import { GuideSearch } from "./guide-search";

export function DocsHeader({ locale, language, theme }: {
  locale: Locale;
  language: Dictionary["language"];
  theme: Dictionary["theme"];
}) {
  const labels = docsLabels[locale];
  const alternate = locale === "en" ? "my" : "en";
  const entries = guides.flatMap(guide => guide.articles[locale].map(article => ({
    title: article.title,
    guide: guide.labels[locale].title,
    href: articleHref(guide.slug, article.slug),
    alternateTitle: guide.articles[alternate].find(item => item.slug === article.slug)?.title ?? "",
  })));
  return (
    <header className="docs-header">
      <div className="docs-header-inner">
        <nav className="docs-header-links" aria-label={labels.navigation}>
          <Link className="docs-wordmark" href="/docs" aria-label={labels.title}>
            <Image src="/logo.png" alt="" width={30} height={30} />
            <span>{labels.brand}</span>
          </Link>
          <Link className="docs-website-link" href="/">{labels.website}</Link>
        </nav>
        <GuideSearch entries={entries} label={labels.search} clearLabel={labels.searchClose} noResults={labels.noResults} />
        <div className="docs-header-tools">
          <LanguageToggle locale={locale} labels={language} />
          <ThemeToggle labels={theme} />
        </div>
      </div>
    </header>
  );
}
