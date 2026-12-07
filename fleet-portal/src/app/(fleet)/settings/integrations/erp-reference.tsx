"use client";

import { useState } from "react";
import { Button } from "@dco/ui/components/button";
import type { components } from "@/lib/api/schema";

type Reference = components["schemas"]["ErpReference"];

const expense = {
  id: "c406f663-6d87-47f8-b99a-20bb41972713",
  incurred_on: "2026-12-01",
  category: "maintenance",
  amount: "185000.00",
  currency: "MMK",
  vehicle: { id: "a75bc012-c9da-46e2-bef3-1096a198d999", label: "Truck 07" },
  source: { type: "service_record", id: "0685134c-c707-47b3-9acf-a260fa96bb29" },
};

const fields = [
  ["id", "UUID", "Stable expense ID. Use it to update the same ERP record."],
  ["incurred_on", "Date", "Local business date in YYYY-MM-DD format."],
  ["category", "String", "Recorded expense category."],
  ["amount", "Decimal string", "Exact recorded amount, such as \"185000.00\"."],
  ["currency", "String or null", "Recorded currency code. Leave unknown currencies out of currency totals. The correction example below shows a null value."],
  ["vehicle.id", "UUID", "Stable reference for ERP asset mapping."],
  ["vehicle.label", "String", "Fleet vehicle label."],
  ["source", "Object or null", "Source type and ID, such as a fuel log or service record. A standalone expense can have a null source."],
];

function Example({ title, code }: { title: string; code: string }) {
  const [message, setMessage] = useState("");
  return <div className="min-w-0 overflow-hidden rounded-md border border-line-subtle">
    <div className="flex flex-wrap items-center justify-between gap-2 bg-panel px-4 py-2">
      <h4 className="font-medium">{title}</h4>
      <Button size="sm" variant="secondary" onClick={async () => {
        try { await navigator.clipboard.writeText(code); setMessage("Example copied."); }
        catch { setMessage("Select the example to copy it manually."); }
      }}>Copy example</Button>
    </div>
    <pre tabIndex={0} aria-label={title} className="overflow-x-auto p-4 text-xs focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus"><code>{code}</code></pre>
    {message && <p role="status" className="px-4 pb-2 text-sm">{message}</p>}
  </div>;
}

export function ErpReference({ config }: { config: Reference }) {
  const endpoint = `${config.base_url}/external/expenses`;
  // Quote the deployed URL as a literal, even if its configuration contains shell metacharacters.
  const quote = (value: string) => `'${value.replaceAll("'", "'\"'\"'")}'`;
  const header = " -H \"X-API-Key: $DCO_ERP_API_KEY\"";
  return <div className="space-y-8">
    <section className="space-y-3">
      <h2 className="font-display text-xl font-semibold">Recorded expenses</h2>
      <p className="max-w-prose text-ink-muted">The API reads recorded fleet expenses across all branches. Use HTTPS and send the key in the <code>X-API-Key</code> header from your ERP server.</p>
      <dl className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
        {[["Initial import", endpoint], ["Subsequent changes", `${endpoint}/changes`]].map(([label, url]) =>
          <div key={label} className="flex flex-wrap items-baseline gap-x-4 gap-y-1 p-3">
            <dt className="w-40 font-medium">{label}</dt><dd className="min-w-0 break-all font-mono text-sm">GET {url}</dd>
          </div>)}
      </dl>
    </section>
    <section className="space-y-3">
      <h3 className="font-display text-lg font-semibold">Initial import</h3>
      <p className="max-w-prose text-ink-muted">Omit the start date to import all available history. Otherwise supply an inclusive <code>incurred_from</code> date on the first request. Continue with <code>next_cursor</code>. The final page includes <code>change_cursor</code>, even for an empty import.</p>
      <div className="grid min-w-0 gap-3 lg:grid-cols-2">
        <Example title="Request" code={`curl ${quote(endpoint + "?incurred_from=2026-12-01")}${header}`} />
        <Example title="Final page" code={JSON.stringify({ items: [expense], next_cursor: null, change_cursor: "CHANGE_CURSOR" }, null, 2)} />
      </div>
    </section>
    <section className="space-y-3">
      <h3 className="font-display text-lg font-semibold">Expense fields</h3>
      <div className="grid gap-3 lg:grid-cols-[minmax(12rem,1fr)_3fr]">
        <div className="rounded-md border border-line-subtle bg-panel p-4">
          <p className="text-sm text-ink-muted">Example repair · 1 Dec 2026</p>
          <p className="font-display text-xl font-semibold">Truck 07</p>
          <p className="mt-2 font-medium">185,000 MMK</p>
        </div>
        <dl className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
          {fields.map(([field, type, meaning]) => <div key={field} className="grid gap-1 p-3 sm:grid-cols-[9rem_1fr]">
            <dt className="font-mono text-sm">{field}<span className="block font-sans text-xs text-ink-muted">{type}</span></dt>
            <dd className="text-sm">{meaning}</dd>
          </div>)}
        </dl>
      </div>
    </section>
    <section className="space-y-3">
      <h3 className="font-display text-lg font-semibold">Subsequent changes</h3>
      <p className="max-w-prose text-ink-muted">Apply upserts and deletions by expense ID. Save the next cursor after applying the page, including an empty page. Changes can affect expenses dated before the initial import start date. Reapply your date filter to each upsert if your report has a date boundary.</p>
      <div className="grid min-w-0 gap-3 lg:grid-cols-2">
        <Example title="Request" code={`curl --get ${quote(endpoint + "/changes")} --data-urlencode "cursor=$DCO_ERP_CURSOR"${header}`} />
        <Example title="Correction and deletion" code={JSON.stringify({
          items: [{ operation: "upsert", expense: { ...expense, amount: "180000.00", currency: null } },
            { operation: "delete", id: "7b437485-572c-4f32-81a4-383547128688" }],
          next_cursor: "NEXT_CHANGE_CURSOR", has_more: false,
        }, null, 2)} />
      </div>
    </section>
    <section className="space-y-2">
      <h3 className="font-display text-lg font-semibold">Limits and recovery</h3>
      <p className="max-w-prose text-ink-muted">Use up to {config.max_page_size} rows per request and {config.requests_per_minute} requests per minute per connection. Cursors expire after {config.cursor_days} days.</p>
      <ul className="list-disc space-y-1 pl-5 text-sm">
        <li><code>400</code> or <code>422</code>. Check the cursor, endpoint, and query parameters.</li>
        <li><code>401</code>. Check whether the key was replaced, expired, or revoked.</li>
        <li><code>410</code>. Run a fresh import, replace the corresponding imported dataset, then resume from its new change cursor.</li>
        <li><code>429</code> or <code>503</code>. Wait for the time in <code>Retry-After</code>, then retry the same request.</li>
      </ul>
    </section>
  </div>;
}
