// Match the public site's fallback, including partially translated lists.
export function mergeCatalog<T>(base: T, translation: unknown): T {
  if (typeof base === "string") {
    return (typeof translation === "string" && translation.trim() ? translation : base) as T;
  }
  if (Array.isArray(base)) {
    return base.map((item, index) => mergeCatalog(item, Array.isArray(translation) ? translation[index] : undefined)) as T;
  }
  if (base && typeof base === "object") {
    const entries = Object.entries(base);
    const overrides = translation && typeof translation === "object" ? translation : {};
    return Object.fromEntries(entries.map(([key, value]) => [key, mergeCatalog(value, Reflect.get(overrides, key))])) as T;
  }
  return base;
}
