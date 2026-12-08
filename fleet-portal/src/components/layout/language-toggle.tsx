"use client";

import { useRouter } from "next/navigation";
import { useTransition } from "react";
import { useFleetCopy, useFleetLocale } from "@/i18n/context";
import { LOCALE_COOKIE, type Locale } from "@/i18n/locales";

const languages = [
  { locale: "en", name: "EN", label: "english" },
  { locale: "my", name: "မြန်မာ", label: "burmese" },
] as const;

export function LanguageToggle({ className = "" }: { className?: string }) {
  const { locale } = useFleetLocale();
  const labels = useFleetCopy("language");
  const router = useRouter();
  const [pending, startTransition] = useTransition();

  function choose(next: Locale) {
    if (next === locale || pending) return;
    document.cookie = `${LOCALE_COOKIE}=${next}; path=/; max-age=31536000; samesite=lax`;
    if (!document.cookie.split(";").some((cookie) => cookie.trim() === `${LOCALE_COOKIE}=${next}`)) return;
    document.documentElement.lang = next;
    startTransition(() => router.refresh());
  }

  return (
    <div role="group" aria-label={labels.group} aria-busy={pending || undefined}
      className={`inline-flex min-h-9 shrink-0 items-center gap-0.5 rounded-md border border-line-subtle bg-card p-0.5 ${className}`}>
      {languages.map((language) => (
        <button key={language.locale} type="button" lang={language.locale}
          aria-pressed={locale === language.locale} aria-disabled={pending || undefined}
          title={labels[language.label]}
          onClick={() => choose(language.locale)}
          className={`min-h-8 rounded-sm px-2 text-xs font-semibold focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-focus ${locale === language.locale ? "bg-skeleton text-ink" : "text-ink-muted hover:bg-panel hover:text-ink"}`}>
          <span aria-hidden="true">{language.name}</span>
          <span className="sr-only">{language.locale === "my" ? language.name : "English"}</span>
        </button>
      ))}
    </div>
  );
}
