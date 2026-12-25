"use client";

import { useState } from "react";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { apiGet, apiPatch } from "@/lib/api/client";
import { HistoryNavigation } from "@/components/billing/history-navigation";
import { Card } from "@dco/ui/components/card";
import { Input } from "@dco/ui/components/input";
import { Button } from "@dco/ui/components/button";
import { AdminGuideHeader } from "@/components/layout/admin-guide-header";
import { Modal } from "@dco/ui/components/modal";
import { EmptyState } from "@dco/ui/components/empty-state";
export type Price = {
  id: string;
  name: string;
  priceVersion: number;
  priceMonthlyMmk: number;
  priceAnnualMmk: number;
  priceMonthlyUsd: string;
  priceAnnualUsd: string;
  vehicleLimit: number | null;
  sharingLimit: number | null;
  storageBytes: number;
};

type PriceChange = { id: number; at: string; adminUserId: string; detail: unknown };

const tabs = [
  { value: "plans", label: "Plans" },
  { value: "history", label: "Price history" },
] as const;

export default function PricingPage() {
  const [tab, setTab] = useState<(typeof tabs)[number]["value"]>("plans");
  const [editing, setEditing] = useState<Price | null>(null);
  const [published, setPublished] = useState("");
  const history = useQuery({
    queryKey: ["prices", "history"],
    queryFn: () => apiGet<{ items: PriceChange[] }>("/admin/price-history"),
    enabled: tab === "history",
  });
  const prices = useQuery({
    queryKey: ["prices"],
    queryFn: () => apiGet<{ items: Price[] }>("/admin/prices"),
  });
  const active = tab === "plans" ? prices : history;

  return (
    <div className="space-y-6">
      <AdminGuideHeader guide="pricing" title="Plans & Pricing" description="Set direct sale and public plan prices. Google Play and Apple manage store prices separately." />
      <HistoryNavigation label="Pricing" options={tabs} value={tab} onChange={setTab} />
      {published && <p role="status" className="text-sm text-success">{published} prices published.</p>}
      <Card>
        {active.isLoading && <p className="p-6" role="status">Loading prices…</p>}
        {active.error && <p className="p-6 text-danger" role="alert">{active.error.message}</p>}
        {tab === "plans" && prices.data && (prices.data.items.length === 0 ? (
          <EmptyState title="No plans available" description="Check the plan catalog before editing prices." />
        ) : (
          <ul className="divide-y divide-line-subtle">
            {prices.data.items.map(price => (
              <li key={price.id} className="grid items-center gap-4 p-5 text-sm lg:grid-cols-[2fr_1fr_1fr_7rem]">
                <div>
                  <h2 className="font-display text-lg font-semibold">{price.name}</h2>
                  <p className="text-ink-caption">
                    {price.vehicleLimit ?? "Unlimited"} vehicles, {price.sharingLimit ?? "Unlimited"} shares,
                    {" "}{Math.round(price.storageBytes / 1048576)} MB storage
                  </p>
                </div>
                <dl className="grid grid-cols-2 gap-3 tabular-nums lg:col-span-2">
                  <div>
                    <dt className="mb-1 text-ink-caption">Monthly</dt>
                    <dd>{price.priceMonthlyMmk.toLocaleString()} MMK</dd>
                    <dd>{price.priceMonthlyUsd} USD</dd>
                  </div>
                  <div>
                    <dt className="mb-1 text-ink-caption">Annual</dt>
                    <dd>{price.priceAnnualMmk.toLocaleString()} MMK</dd>
                    <dd>{price.priceAnnualUsd} USD</dd>
                  </div>
                </dl>
                {price.id === "free" ? <span className="text-ink-caption">Read only</span> : (
                  <Button variant="secondary" size="sm" onClick={() => {
                    setPublished("");
                    setEditing(price);
                  }}>Edit prices</Button>
                )}
              </li>
            ))}
          </ul>
        ))}
        {tab === "history" && history.data && (history.data.items.length === 0 ? (
          <EmptyState title="No price changes" description="Published prices will appear here." />
        ) : (
          <div className="divide-y divide-line-subtle">
            {history.data.items.map(change => (
              <details key={change.id} className="p-4 text-sm">
                <summary className="cursor-pointer break-words">{change.at} · admin {change.adminUserId}</summary>
                <pre className="mt-3 whitespace-pre-wrap break-all">{JSON.stringify(change.detail, null, 2)}</pre>
              </details>
            ))}
          </div>
        ))}
      </Card>
      {editing && <PriceEditor price={editing} onClose={() => setEditing(null)} onPublished={() => {
        setPublished(editing.name);
        setEditing(null);
      }} />}
    </div>
  );
}

function PriceEditor({ price, onClose, onPublished }: { price: Price; onClose: () => void; onPublished: () => void }) {
  const qc = useQueryClient();
  const [values, setValues] = useState([
    String(price.priceMonthlyMmk), String(price.priceAnnualMmk), price.priceMonthlyUsd, price.priceAnnualUsd,
  ]);
  const mutation = useMutation({
    mutationFn: () => apiPatch(`/admin/prices/${price.id}`, {
      version: price.priceVersion,
      monthly_mmk: Number(values[0]),
      annual_mmk: Number(values[1]),
      monthly_usd: Number(values[2]),
      annual_usd: Number(values[3]),
    }),
    onSuccess: async () => {
      await qc.invalidateQueries({ queryKey: ["prices"] });
      onPublished();
    },
  });
  return (
    <Modal open title={`Edit ${price.name} prices`} onClose={() => { if (!mutation.isPending) onClose(); }}
      footer={<div className="flex justify-end gap-3">
        <Button size="sm" variant="secondary" disabled={mutation.isPending} onClick={onClose}>Cancel</Button>
        <Button size="sm" form="edit-prices" type="submit" disabled={mutation.isPending}>
          {mutation.isPending ? "Publishing…" : "Publish prices"}
        </Button>
      </div>}>
      <form id="edit-prices" className="space-y-4" onSubmit={e => {
        e.preventDefault();
        if (window.confirm(`Publish ${price.name} prices immediately?\nMonthly: ${values[0]} MMK / $${values[2]}\nAnnual: ${values[1]} MMK / $${values[3]}\nExisting purchases and store prices remain unchanged.`)) {
          mutation.mutate();
        }
      }}>
        <p>Benefits, existing purchases and store prices stay the same.</p>
        <div className="grid gap-4 sm:grid-cols-2">
          {["Monthly MMK", "Annual MMK", "Monthly USD", "Annual USD"].map((label, i) => (
            <Input key={label} label={label} type="number" min={0} max={1000000000} step={i < 2 ? 1 : 0.01}
              required value={values[i]} onChange={e => setValues(values.map((v, j) => i === j ? e.target.value : v))} />
          ))}
        </div>
        {mutation.error && <p role="alert" className="text-danger">{mutation.error.message}</p>}
      </form>
    </Modal>
  );
}
