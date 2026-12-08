export type Locale = "en" | "my";

export const DEFAULT_LOCALE: Locale = "en";
export const LOCALE_COOKIE = "dco_locale";

export function parseLocale(value: string | undefined): Locale {
  return value === "my" ? value : DEFAULT_LOCALE;
}
