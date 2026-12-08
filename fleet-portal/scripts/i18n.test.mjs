import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { formatMessage } from "../src/i18n/format.ts";
import { parseLocale } from "../src/i18n/locales.ts";
import { mergeCatalog } from "../src/i18n/merge.ts";

const readCatalog = (locale) =>
  JSON.parse(readFileSync(new URL(`../src/i18n/dictionaries/${locale}.json`, import.meta.url), "utf8"));
const placeholders = (value) => [...value.matchAll(/\{(\w+)\}/g)].map((match) => match[1]).sort();

function checkCatalog(english, burmese, path = "dictionary") {
  if (typeof english === "string") {
    assert(english.trim(), `Empty English source at ${path}`);
    assert.equal(typeof burmese, "string", `Expected text at ${path}`);
    if (burmese.trim()) assert.deepEqual(placeholders(burmese), placeholders(english), `Placeholders at ${path}`);
    return;
  }
  assert(burmese && typeof burmese === "object", `Expected a collection at ${path}`);
  assert.equal(Array.isArray(burmese), Array.isArray(english), `Collection type at ${path}`);
  assert.deepEqual(Object.keys(burmese).sort(), Object.keys(english).sort(), `Catalog keys at ${path}`);
  for (const [key, value] of Object.entries(english)) checkCatalog(value, burmese[key], `${path}.${key}`);
}

test("Burmese catalog mirrors English and keeps each message's placeholders", () => {
  checkCatalog(readCatalog("en"), readCatalog("my"));
});

test("a partially translated guide falls back for blank or missing entries", () => {
  const en = { heading: "Guide", steps: ["First", "Second", "Third"], note: "Note" };
  const my = { heading: "လမ်းညွှန်", steps: ["ပထမ", "  "], extra: "Ignored" };
  assert.deepEqual(mergeCatalog(en, my), { heading: "လမ်းညွှန်", steps: ["ပထမ", "Second", "Third"], note: "Note" });
});

test("locale defaults to English and rejects unknown cookie values", () => {
  assert.equal(parseLocale(undefined), "en");
  assert.equal(parseLocale("invalid"), "en");
  assert.equal(parseLocale("en"), "en");
  assert.equal(parseLocale("my"), "my");
});

test("messages can reorder named placeholders and interpolate zero", () => {
  assert.equal(formatMessage("{vehicle}: {count} trips", { count: 0, vehicle: "Truck 07" }), "Truck 07: 0 trips");
});
