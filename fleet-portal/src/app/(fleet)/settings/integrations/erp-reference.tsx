"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import type { ReactNode } from "react";
import { formatMessage } from "@/i18n/format";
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


function inlineCode(message: string, code: Readonly<Record<string, string>>): ReactNode {
  return message.split(/(\{\w+\})/).map((part, index) => {
    const placeholder = part.slice(1, -1);
    return part.startsWith("{") && Object.hasOwn(code, placeholder) ? <code key={index}>{code[placeholder]}</code> : part;
  });
}

function Example({ title, code }: { title: string; code: string }) {
  const copy = useFleetCopy("erpReference");
  const [message, setMessage] = useFleetMessageState("erpReference", "");
  return <div className="min-w-0 overflow-hidden rounded-md border border-line-subtle">
    <div className="flex flex-wrap items-center justify-between gap-2 bg-panel px-4 py-2">
      <h4 className="font-medium">{title}</h4>
      <Button size="sm" variant="secondary" onClick={async () => {
        try { await navigator.clipboard.writeText(code); setMessage({ key: "exampleCopied" }); }
        catch { setMessage({ key: "selectTheExampleToCopyItManually" }); }
      }}>{copy.copyExample}</Button>
    </div>
    <pre tabIndex={0} aria-label={title} className="overflow-x-auto p-4 text-xs focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus"><code>{code}</code></pre>
    {message && <p role="status" className="px-4 pb-2 text-sm">{message}</p>}
  </div>;
}

export function ErpReference({ config }: { config: Reference }) {
  const copy = useFleetCopy("erpReference");
  const fields = [
    ["id", copy.uuid, copy.stableExpenseIdUseItToUpdateThe],
    ["incurred_on", copy.date, copy.localBusinessDateInYyyyMmDdFormat],
    ["category", copy.string, copy.recordedExpenseCategory],
    ["amount", copy.decimalString, copy.exactRecordedAmountSuchAs18500000],
    ["currency", copy.stringOrNull, copy.recordedCurrencyCodeLeaveUnknownCurrenciesOutOf],
    ["vehicle.id", copy.uuid, copy.stableReferenceForErpAssetMapping],
    ["vehicle.label", copy.string, copy.fleetVehicleLabel],
    ["source", copy.objectOrNull, copy.sourceTypeAndIdSuchAsAFuel],
  ];
  const endpoint = `${config.base_url}/external/expenses`;
  // Quote the deployed URL as a literal, even if its configuration contains shell metacharacters.
  const quote = (value: string) => `'${value.replaceAll("'", "'\"'\"'")}'`;
  const header = ' -H "X-API-Key: $DCO_ERP_API_KEY"';
  return <div className="space-y-8">
    <section className="space-y-3">
      <h2 className="font-display text-xl font-semibold">{copy.recordedExpenses}</h2>
      <p className="max-w-prose text-ink-muted">{inlineCode(copy.authenticationInstructions, { header: "X-API-Key" })}</p>
      <dl className="divide-y divide-line-subtle rounded-md border border-line-subtle bg-card">
        {[[copy.initialImport, endpoint], [copy.subsequentChanges, `${endpoint}/changes`]].map(([label, url]) =>
          <div key={url} className="flex flex-wrap items-baseline gap-x-4 gap-y-1 p-3">
            <dt className="w-40 font-medium">{label}</dt><dd className="min-w-0 break-all font-mono text-sm">GET {url}</dd>
          </div>)}
      </dl>
    </section>
    <section className="space-y-3">
      <h3 className="font-display text-lg font-semibold">{copy.initialImport}</h3>
      <p className="max-w-prose text-ink-muted">{inlineCode(copy.initialImportInstructions, { startDate: "incurred_from", nextCursor: "next_cursor", changeCursor: "change_cursor" })}</p>
      <div className="grid min-w-0 gap-3 lg:grid-cols-2">
        <Example title={copy.request} code={`curl ${quote(endpoint + "?incurred_from=2026-12-01")}${header}`} />
        <Example title={copy.finalPage} code={JSON.stringify({ items: [expense], next_cursor: null, change_cursor: "CHANGE_CURSOR" }, null, 2)} />
      </div>
    </section>
    <section className="space-y-3">
      <h3 className="font-display text-lg font-semibold">{copy.expenseFields}</h3>
      <div className="grid gap-3 lg:grid-cols-[minmax(12rem,1fr)_3fr]">
        <div className="rounded-md border border-line-subtle bg-panel p-4">
          <p className="text-sm text-ink-muted">{copy.exampleRepair1Dec2026}</p>
          <p className="font-display text-xl font-semibold">{copy.truck07}</p>
          <p className="mt-2 font-medium">{copy.text185000Mmk}</p>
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
      <h3 className="font-display text-lg font-semibold">{copy.subsequentChanges}</h3>
      <p className="max-w-prose text-ink-muted">{copy.applyUpsertsAndDeletionsByExpenseIdSave}</p>
      <div className="grid min-w-0 gap-3 lg:grid-cols-2">
        <Example title={copy.request} code={`curl --get ${quote(endpoint + "/changes")} --data-urlencode "cursor=$DCO_ERP_CURSOR"${header}`} />
        <Example title={copy.correctionAndDeletion} code={JSON.stringify({
          items: [{ operation: "upsert", expense: { ...expense, amount: "180000.00", currency: null } },
            { operation: "delete", id: "7b437485-572c-4f32-81a4-383547128688" }],
          next_cursor: "NEXT_CHANGE_CURSOR", has_more: false,
        }, null, 2)} />
      </div>
    </section>
    <section className="space-y-2">
      <h3 className="font-display text-lg font-semibold">{copy.limitsAndRecovery}</h3>
      <p className="max-w-prose text-ink-muted">{formatMessage(copy.useUpToRowsPerRequestAndRequests, { max_page_size: String(config.max_page_size ?? ""), requests_per_minute: String(config.requests_per_minute ?? ""), cursor_days: String(config.cursor_days ?? "") })}</p>
      <ul className="list-disc space-y-1 pl-5 text-sm">
        <li><code>400</code>{" "}{copy.or}{" "}<code>422</code>{copy.checkTheCursorEndpointAndQueryParameters}</li>
        <li><code>401</code>{copy.checkWhetherTheKeyWasReplacedExpiredOr}</li>
        <li><code>410</code>{copy.runAFreshImportReplaceTheCorrespondingImported}</li>
        <li><code>429</code>{" "}{copy.or}{" "}<code>503</code>{copy.waitForTheTimeIn}{" "}<code>Retry-After</code>{copy.thenRetryTheSameRequest}</li>
      </ul>
    </section>
  </div>;
}
