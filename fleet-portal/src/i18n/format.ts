export function formatMessage(message: string, values: Record<string, string | number>): string {
  return message.replace(/\{(\w+)\}/g, (token, name: string) =>
    Object.hasOwn(values, name) ? String(values[name]) : token,
  );
}

export function lookupLabel(labels: Readonly<Record<string, string>>, key: string | null | undefined) {
  return key && Object.hasOwn(labels, key) ? labels[key] : undefined;
}
