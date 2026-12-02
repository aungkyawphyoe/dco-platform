"use client";

import Link from "next/link";
import { useEffect, useId, useRef, useState } from "react";

type Entry = {
  title: string;
  guide: string;
  href: string;
  alternateTitle: string;
};

function normalize(value: string) {
  return value.trim().normalize("NFC").toLowerCase();
}

export function GuideSearch({ entries, label, clearLabel, noResults }: {
  entries: Entry[];
  label: string;
  clearLabel: string;
  noResults: string;
}) {
  const [query, setQuery] = useState("");
  const input = useRef<HTMLInputElement>(null);
  const id = useId();
  const term = normalize(query);
  const matches = term ? entries.filter(entry =>
    normalize(`${entry.title} ${entry.guide} ${entry.alternateTitle}`).includes(term),
  ) : [];

  useEffect(() => {
    function focusSearch(event: KeyboardEvent) {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
        event.preventDefault();
        input.current?.focus();
      }
    }
    window.addEventListener("keydown", focusSearch);
    return () => window.removeEventListener("keydown", focusSearch);
  }, []);

  return (
    <div className="docs-search" role="search" aria-label={label}
      onKeyDown={event => {
        if (event.key === "Escape" && query) {
          event.preventDefault();
          setQuery("");
          input.current?.focus();
        }
      }}>
      <label className="sr-only" htmlFor={id}>{label}</label>
      <div className="docs-search-field">
        <input id={id} ref={input} type="search" placeholder={label} value={query}
          aria-controls={term ? `${id}-results` : undefined}
          onChange={event => setQuery(event.target.value)} />
        {query && <button type="button" aria-label={clearLabel} onClick={() => {
          setQuery("");
          input.current?.focus();
        }}>×</button>}
      </div>
      {term && <div className="docs-search-results" id={`${id}-results`}>
        {matches.length > 0 ? <ul>{matches.map(entry => (
          <li key={entry.href}>
            <Link href={entry.href} onClick={() => setQuery("")}>
              {entry.title}
              <small>{entry.guide}</small>
            </Link>
          </li>
        ))}</ul> : <p role="status">{noResults}</p>}
      </div>}
    </div>
  );
}
