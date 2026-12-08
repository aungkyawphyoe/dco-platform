import { mergeCatalog } from "./merge";
import { cookies } from "next/headers";
import { DEFAULT_LOCALE, LOCALE_COOKIE, parseLocale } from "./locales";
import en from "./dictionaries/en.json";
import my from "./dictionaries/my.json";
import type { Dictionary } from "./types";

const burmese: Dictionary = mergeCatalog(en, my);

export async function getFleetCopy() {
  const locale = parseLocale((await cookies()).get(LOCALE_COOKIE)?.value);
  return { locale, dictionary: locale === DEFAULT_LOCALE ? en : burmese };
}
