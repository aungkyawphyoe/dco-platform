import Link from "next/link";
import type { Dictionary } from "@/i18n/types";
import { HAS_PLAY_STORE, PLAY_STORE_URL } from "@/content/site";
import type { BillingPeriod, MarketingPricingPlan } from "@/lib/pricing";

type PricingCardProps = {
  plan: MarketingPricingPlan;
  period: BillingPeriod;
  copy: Dictionary["pricing"]["card"];
};

function formatMmk(amount: number): string {
  return `${amount.toLocaleString("en-US")} MMK`;
}

function formatUsd(amount: number): string {
  return amount === 0 ? "$0" : `$${amount.toFixed(2).replace(/\.00$/, "")}`;
}

function formatStorage(bytes: number): string {
  const gb = 1024 * 1024 * 1024;
  const mb = 1024 * 1024;
  if (bytes >= gb) {
    const value = bytes / gb;
    return `${Number.isInteger(value) ? value : value.toFixed(1)} GB`;
  }
  return `${Math.round(bytes / mb)} MB`;
}

function formatLimit(value: number | null, unlimited: string): string {
  return value === null ? unlimited : String(value);
}

function badgeFor(plan: MarketingPricingPlan, copy: Dictionary["pricing"]["card"]): string | null {
  if (plan.highlighted) return copy.mostPopular;
  if (plan.audience === "fleet") return copy.forBusiness;
  if (plan.id === "free") return null;
  return null;
}

export function PricingCard({ plan, period, copy }: PricingCardProps) {
  const badge = badgeFor(plan, copy);
  const highlighted = plan.highlighted;
  const pricePeriod = period === "monthly" ? copy.perMonth : copy.perYear;

  return (
    <article
      className={`surface relative flex h-full flex-col gap-5 p-6 ${
        highlighted ? "featured-plan" : ""
      }`}
    >
      {badge && (
        <span
          className={`absolute -top-3 left-6 ${
            highlighted ? "btn-gloss rounded-full px-3 py-1 text-xs font-semibold" : "pill pill-info"
          }`}
        >
          {badge}
        </span>
      )}

      <header className="flex flex-col gap-1">
        <h3 className="font-display text-xl font-semibold tracking-tight">{plan.name}</h3>
        <p className="text-sm text-ink-muted">{plan.tagline}</p>
      </header>

      {plan.audience === "fleet" ? (
        <div className="flex min-h-16 items-center">
          <Link href="/demo" className="action w-full">
            {copy.contactSales}
          </Link>
        </div>
      ) : (
        <>
          <div className="flex items-baseline gap-2">
            <span className="font-display text-4xl font-semibold tracking-tight">
              {formatMmk(plan.prices[period].mmk)}
            </span>
            <span className="text-sm text-ink-faint">{pricePeriod}</span>
          </div>
          <p className="-mt-3 text-xs text-ink-caption">
            {formatUsd(plan.prices[period].usd)} {pricePeriod} · {period === "annual" ? copy.billedYearly : copy.billedMonthly}
          </p>
        </>
      )}

      <dl className="plan-limits">
        {[
          [copy.vehicles, formatLimit(plan.limits.vehicles, copy.unlimited)],
          [copy.sharing, formatLimit(plan.limits.sharing, copy.unlimited)],
          [copy.capacity, formatStorage(plan.limits.storage_bytes)],
        ].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value}</dd></div>)}
      </dl>
      <ul className="flex flex-col gap-2.5 border-t border-line-subtle pt-4">
        {plan.features.map((feature) => (
          <li key={feature} className="flex items-start gap-2 text-sm text-ink-muted">
            <svg
              aria-hidden="true"
              viewBox="0 0 20 20"
              fill="currentColor"
              className="mt-0.5 h-4 w-4 shrink-0 text-gold"
            >
              <path
                fillRule="evenodd"
                d="M16.7 5.3a1 1 0 0 1 0 1.4l-7.5 7.5a1 1 0 0 1-1.4 0l-3.5-3.5a1 1 0 1 1 1.4-1.4l2.8 2.8 6.8-6.8a1 1 0 0 1 1.4 0Z"
                clipRule="evenodd"
              />
            </svg>
            {feature}
          </li>
        ))}

      </ul>

      <div className="mt-auto">
        {plan.audience === "fleet" ? (
          <Link
            href="/fleet"
            className="surface card-hover flex h-11 w-full items-center justify-center rounded-full text-sm font-semibold text-ink"
          >
            {copy.exploreFleet}
          </Link>
        ) : (
          <Link
            href={plan.id === "free" || !HAS_PLAY_STORE ? "/personal" : PLAY_STORE_URL}
            target={plan.id === "free" || !HAS_PLAY_STORE ? undefined : "_blank"}
            rel={plan.id === "free" || !HAS_PLAY_STORE ? undefined : "noopener noreferrer"}
            className={`flex h-11 w-full items-center justify-center rounded-full text-sm font-semibold ${
              highlighted
                ? "btn-gloss"
                : "surface card-hover text-ink"
            }`}
          >
            {plan.id === "free" || !HAS_PLAY_STORE ? copy.startFree : copy.getTheApp}
          </Link>
        )}
      </div>
    </article>
  );
}
