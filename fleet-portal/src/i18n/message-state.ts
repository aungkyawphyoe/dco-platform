"use client";

import { useState } from "react";
import { useFleetCopy } from "./context";
import { formatMessage } from "./format";
import type { Dictionary } from "./types";

export type Message<Key extends PropertyKey> = { key: Key; values?: Record<string, string | number> };

export type TextKey<Section> = {
  [Key in keyof Section]: Section[Key] extends string ? Key : never;
}[keyof Section];

export function useFleetMessageState<Section extends keyof Dictionary, Empty extends "" | null>(
  section: Section,
  initial: Empty,
) {
  const copy = useFleetCopy(section);
  const [message, setMessage] = useState<string | Message<TextKey<Dictionary[Section]>> | Empty>(initial);
  if (!message || typeof message === "string") return [message, setMessage] as const;

  const text = String(copy[message.key]);
  return [message.values ? formatMessage(text, message.values) : text, setMessage] as const;
}
