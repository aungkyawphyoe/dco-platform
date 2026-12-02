import type { Locale } from "@/i18n/locales";
import { docsLabels } from "./labels";
import type { DocArticle } from "./types";

export function getArticleSections(article: DocArticle, locale: Locale) {
  const labels = docsLabels[locale];
  const sections = new Map<string, string>();
  for (const block of article.blocks) {
    if (block.kind === "steps" && !sections.has("steps")) {
      sections.set("steps", block.heading ?? labels.steps);
    }
    if (block.kind === "table" && !sections.has("reference")) {
      sections.set("reference", block.heading ?? labels.reference);
    }
    if (block.kind === "screenshot" && !sections.has("screenshot")) {
      sections.set("screenshot", labels.screenshot);
    }
  }
  return Array.from(sections, ([id, title]) => ({ id, title }));
}
