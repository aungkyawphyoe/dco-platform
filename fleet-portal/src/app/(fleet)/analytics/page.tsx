"use client";

import { useFleetCopy } from "@/i18n/context";
import { formatMessage, lookupLabel } from "@/i18n/format";
import { money as formatMoney } from "@dco/ui/lib/format";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Card } from "@dco/ui/components/card";
import { FleetGuideButton } from "@/components/guides/fleet-guide-header";
import { useState, useRef, useEffect, useId, ReactNode } from "react";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { apiGet, apiPut, apiRequest } from "@/lib/api/client";
import { parseApiError } from "@/lib/api/errors";
import { useOrgId, useOrgRole } from "@/lib/auth/session-context";
import type { AnalyticsReport, AnalyticsExpense } from "@/lib/api/analytics";
import styles from "./report.module.css";

type Settings = { currency: string | null; timezone: string };
type Filter = {
  preset: string;
  from: string;
  to: string;
  vehicles: string[];
  active: boolean;
};
const readable = (s: string) =>
  s.replaceAll("_", " ").replace(/^./, c => c.toUpperCase());
const formatNumber = (unavailable: string, n: number | null, digits = 1) =>
  n == null
    ? unavailable
    : new Intl.NumberFormat("en", { maximumFractionDigits: digits }).format(n);
const categoryColor = (c: string) =>
  `var(--chart-${
    ["fuel", "maintenance", "insurance", "parking", "tolls", "parts"].includes(
      c
    )
      ? c
      : "other"
  })`;
const monthLabel = (s: string) =>
  new Date(`${s}-01T00:00:00Z`).toLocaleDateString("en", {
    month: "short",
    year: "2-digit",
    timeZone: "UTC"
  });
function presetRange(preset: string, today: string) {
  const date = new Date(`${today}T00:00:00Z`),
    y = date.getUTCFullYear(),
    m = date.getUTCMonth();
  const iso = (d: Date) => d.toISOString().slice(0, 10);
  return {
    from: iso(
      new Date(
        Date.UTC(
          y,
          m -
            (preset === "last12"
              ? 11
              : preset === "last3"
              ? 2
              : preset === "last"
              ? 1
              : 0),
          1
        )
      )
    ),
    to: preset === "last" ? iso(new Date(Date.UTC(y, m, 0))) : today
  };
}
function queryString(f: Filter, today: string) {
  const range =
    f.preset === "custom"
      ? { from: f.from, to: f.to }
      : presetRange(f.preset, today);
  const p = new URLSearchParams({
    ...range,
    calendar: String(f.preset !== "custom"),
    active: String(f.active)
  });
  if (f.vehicles.length) p.set("vehicles", f.vehicles.join(","));
  return p.toString();
}
function Change({ value }: { value: number | null }) {
  const copy = useFleetCopy("analytics");
  const number = (value: number | null, digits?: number) => formatNumber(copy.unavailable, value, digits);
  return (
    <span className={styles.change}>
      {value == null
        ? copy.noComparableBaseline
        : formatMessage(copy.vsPreviousPeriod, { value: String(value > 0 ? "+" : ""), number: String(number(value)) })}
    </span>
  );
}
function Section({
  title,
  note,
  children
}: {
  title: string;
  note?: string;
  children: ReactNode;
}) {
  return (
    <section className={styles.section}>
      <div className={styles.sectionHeading}>
        <h2>{title}</h2>
        {note && <p>{note}</p>}
      </div>
      {children}
    </section>
  );
}
function Trend({
  values,
  labels,
  unit,
  color = "var(--chart-maintenance)"
}: {
  values: (number | null)[];
  labels: string[];
  unit: string;
  color?: string;
}) {
  const copy = useFleetCopy("analytics");
  const number = (value: number | null, digits?: number) => formatNumber(copy.unavailable, value, digits);
  const valid = values.filter((v): v is number => v !== null),
    max = Math.max(...valid, 1);
  if (!valid.length)
    return (
      <EmptyState
        title={copy.notEnoughReadingsForThisTrend}
        description={copy.addDatedOdometerReadingsAndCompleteFuelOr}
      />
    );
  const x = (i: number) => 38 + (i * 610) / Math.max(values.length - 1, 1),
    y = (n: number) => 135 - (n / max) * 110;
  return (
    <>
      <svg
        className={styles.trend}
        viewBox="0 0 680 170"
        role="img"
        aria-label={formatMessage(copy.byMonthMissingMonthsAreGaps, { unit: String(unit) })}
      >
        {[0, 0.5, 1].map(t => (
          <g key={t}>
            <line
              x1="38"
              x2="650"
              y1={y(max * t)}
              y2={y(max * t)}
              stroke="var(--border-divider)"
            />
            <text x="30" y={y(max * t) + 4} textAnchor="end">
              {number(max * t)}
            </text>
          </g>
        ))}
        {values.map((v, i) =>
          v == null ? null : (
            <g key={i}>
              {i > 0 && values[i - 1] != null && (
                <line
                  x1={x(i - 1)}
                  y1={y(values[i - 1]!)}
                  x2={x(i)}
                  y2={y(v)}
                  stroke={color}
                  strokeWidth="2.5"
                />
              )}
              <circle cx={x(i)} cy={y(v)} r="4" fill={color}>
                <title>
                  {labels[i]}: {number(v, 2)} {unit}
                </title>
              </circle>
              {(values.length <= 6 ||
                i % 2 === 0 ||
                i === values.length - 1) && (
                <text x={x(i)} y="160" textAnchor="middle">
                  {labels[i]}
                </text>
              )}
            </g>
          )
        )}
      </svg>
      <details className={styles.chartData}>
        <summary>{copy.viewMonthlyValues}</summary>
        <dl>
          {values.map((v, i) => (
            <div key={i}>
              <dt>{labels[i]}</dt>
              <dd>
                {number(v, 2)} {v == null ? "" : unit}
              </dd>
            </div>
          ))}
        </dl>
      </details>
    </>
  );
}

type Slice = {
  key: string;
  label: string;
  value: number;
  color: string;
  detail?: string;
  /// Marks spend that has no supporting detail. Hatched so it never reads as
  /// just another named category.
  unallocated?: boolean;
};

/// Fixed order keeps service-type colours stable as the report changes. The
/// expense charts keep their semantic category colours instead.
const serviceColors = [
  "var(--chart-maintenance)",
  "var(--chart-fuel)",
  "var(--chart-parts)",
  "var(--chart-insurance)",
  "var(--chart-parking)",
  "var(--chart-tolls)"
];
const UNALLOCATED = "Unallocated";
const DONUT_RADIUS = 52;
const DONUT_CIRCUMFERENCE = 2 * Math.PI * DONUT_RADIUS;

/// Ring chart with the period total at its centre and a ranked, readable
/// legend. The legend is the accessible version of the chart: every slice is
/// named, quantified, and — when [onSelect] is set — keyboard operable.
function Composition({
  slices,
  centerLabel,
  formatValue,
  money,
  onSelect,
  empty,
  caption
}: {
  slices: Slice[];
  centerLabel: string;
  formatValue: (value: number) => string;
  money: (value: number | null, digits?: number) => string;
  onSelect?: (slice: Slice) => void;
  empty: string;
  caption?: string;
}) {
  const copy = useFleetCopy("analytics");
  const number = (value: number | null, digits?: number) => formatNumber(copy.unavailable, value, digits);
  const visible = slices.filter(slice => slice.value > 0),
    total = visible.reduce((sum, slice) => sum + slice.value, 0),
    patternId = `unallocated-${useId().replace(/:/g, "")}`;
  if (!visible.length || total <= 0)
    return <EmptyState title={empty} />;
  const percent = (value: number) => (value / total) * 100;
  // One decimal keeps the rounded shares from summing to 101% or 99% while
  // still reading as a share, not a measurement.
  const share = (value: number) => number(percent(value), 1);
  let offset = 0;
  return (
    <div className={styles.composition}>
      <div className={styles.donut}>
        <svg
          viewBox="0 0 140 140"
          role="img"
          aria-label={`${centerLabel}: ${formatValue(total)}. ${visible
            .map(slice => formatMessage(copy.percent, { label: String(slice.label), share: String(share(slice.value)) }))
            .join(", ")}.`}
        >
          <defs>
            <pattern
              id={patternId}
              width="6"
              height="6"
              patternUnits="userSpaceOnUse"
              patternTransform="rotate(45)"
            >
              <rect width="6" height="6" fill="var(--bg-secondary)" />
              <line
                x1="0"
                y1="0"
                x2="0"
                y2="6"
                stroke="var(--text-tertiary)"
                strokeWidth="2.5"
              />
            </pattern>
          </defs>
          <circle
            cx="70"
            cy="70"
            r={DONUT_RADIUS}
            fill="none"
            stroke="var(--bg-secondary)"
            strokeWidth="16"
          />
          <g className={styles.donutRing}>
            {visible.map(slice => {
              const length = (slice.value / total) * DONUT_CIRCUMFERENCE,
                dash = length > 3 ? length - 2 : length,
                circle = (
                  <circle
                    key={slice.key}
                    cx="70"
                    cy="70"
                    r={DONUT_RADIUS}
                    fill="none"
                    stroke={
                      slice.unallocated ? `url(#${patternId})` : slice.color
                    }
                    strokeWidth="16"
                    strokeDasharray={`${dash} ${DONUT_CIRCUMFERENCE}`}
                    strokeDashoffset={-offset}
                    transform="rotate(-90 70 70)"
                  >
                    <title>{`${slice.label}: ${money(
                      slice.value
                    )} (${share(slice.value)}%)`}</title>
                  </circle>
                );
              offset += length;
              return circle;
            })}
          </g>
        </svg>
        <div className={styles.donutCenter}>
          <strong>{formatValue(total)}</strong>
          <span>{centerLabel}</span>
        </div>
      </div>
      <div className={styles.compositionBody}>
        <ul className={styles.legend}>
          {visible.map(slice => {
            const content = (
              <>
                <i
                  className={slice.unallocated ? styles.hatched : undefined}
                  style={
                    slice.unallocated ? undefined : { background: slice.color }
                  }
                />
                <span className={styles.legendLabel}>
                  {slice.label}
                  {slice.detail && <small>{slice.detail}</small>}
                </span>
                <span className={styles.legendShare}>
                  {share(slice.value)}%
                </span>
                <strong>{formatValue(slice.value)}</strong>
              </>
            );
            return (
              <li key={slice.key}>
                {onSelect ? (
                  <button
                    type="button"
                    className={styles.legendRow}
                    onClick={() => onSelect(slice)}
                  >
                    {content}
                  </button>
                ) : (
                  <div className={styles.legendRow}>{content}</div>
                )}
              </li>
            );
          })}
        </ul>
        {caption && <p className={styles.caption}>{caption}</p>}
      </div>
    </div>
  );
}

/// Single-series monthly cost. Used by the scoped Maintenance and Expenses
/// reports, where a stacked bar would repeat what the adjacent ring already
/// says.
function ScopedBars({
  months,
  values,
  color,
  formatValue,
  ariaLabel,
  onSelect,
  empty
}: {
  months: { month: string; from: string; to: string }[];
  values: number[];
  color: string;
  formatValue: (value: number) => string;
  ariaLabel: (month: string, value: number) => string;
  onSelect: (month: { month: string; from: string; to: string }) => void;
  empty: string;
}) {
  if (!values.some(value => value > 0))
    return <EmptyState title={empty} />;
  const max = Math.max(...values, 1);
  return (
    <div className={styles.columns}>
      {months.map((month, index) => {
        const value = values[index] ?? 0;
        return (
          <button
            type="button"
            key={month.month}
            className={styles.column}
            onClick={() => onSelect(month)}
            aria-label={ariaLabel(month.month, value)}
          >
            <span className={styles.barValue} aria-hidden={value <= 0}>
              {value > 0 ? formatValue(value) : "\u00A0"}
            </span>
            <span className={styles.barTrack}>
              <span
                className={styles.stack}
                style={{ height: `${(value / max) * 100}%` }}
              >
                <span style={{ background: color, height: "100%" }} />
              </span>
            </span>
            <span>{monthLabel(month.month)}</span>
          </button>
        );
      })}
    </div>
  );
}

function AnalyticsHeading({ title }: { title?: string }) {
  const copy = useFleetCopy("analytics");
  const heading = title ?? copy.fleetAnalytics;
  return (
    <div className={styles.guideHeading}>
      <h1>{heading}</h1>
      <FleetGuideButton guide="analytics" title={heading} />
    </div>
  );
}

export default function AnalyticsPage() {
  const copy = useFleetCopy("analytics");
  const role = useOrgRole(),
    org = useOrgId();
  if (!["org_admin", "org_manager"].includes(role ?? ""))
    return (
      <div className={styles.page}>
        <AnalyticsHeading title={copy.analytics} />
        <p>{copy.fleetAdministratorsAndManagersCanAccessThisReport}</p>
      </div>
    );
  return <Analytics key={org} org={org!} admin={role === "org_admin"} />;
}
function Analytics({ org, admin }: { org: string; admin: boolean }) {
  const copy = useFleetCopy("analytics");
  const vehicleLabels = useFleetCopy("vehicleOptions");
  const number = (value: number | null, digits?: number) => formatNumber(copy.unavailable, value, digits);
  const label = (value: string) => lookupLabel(copy.recordLabels, value) ?? readable(value);
  const base = `/organizations/${org}/analytics`,
    client = useQueryClient();
  const settings = useQuery({
    queryKey: ["analytics-settings", org],
    queryFn: () => apiGet<Settings>(`${base}/settings`)
  });
  const [view, setView] = useState("costs");
  const [timezone, setTimezone] = useState<string | null>(null);
  const save = useMutation({
    mutationFn: () =>
      apiPut<Settings>(`${base}/settings`, {
        timezone: timezone ?? settings.data?.timezone
      }),
    onSuccess: () => {
      void client.invalidateQueries({ queryKey: ["analytics-settings", org] });
      void client.invalidateQueries({ queryKey: ["analytics", org] });
    }
  });
  const today = new Intl.DateTimeFormat("en-CA", {
    timeZone: settings.data?.timezone ?? "UTC",
    year: "numeric",
    month: "2-digit",
    day: "2-digit"
  }).format(new Date());
  const [filter, setFilter] = useState<Filter>({
    preset: "last12",
    ...presetRange("last12", today),
    vehicles: [],
    active: false
  });
  const [draft, setDraft] = useState(filter),
    [downloadError, setDownloadError] = useState(""),
    [downloading, setDownloading] = useState(false);
  const params = queryString(filter, today);
  const report = useQuery({
    queryKey: [
      "analytics",
      org,
      params,
      settings.data?.currency,
      settings.data?.timezone
    ],
    queryFn: () => apiGet<AnalyticsReport>(`${base}/report?${params}`),
    enabled: !!settings.data?.currency
  });
  const [drill, setDrill] = useState<{ title: string; params: string } | null>(
    null
  );
  const [sort, setSort] = useState<{
    key:
      | "name"
      | "total_cost"
      | "distance_km"
      | "cost_per_km"
      | "cost_per_day"
      | "efficiency";
    desc: boolean;
  }>({ key: "total_cost", desc: true });
  const [trend, setTrend] = useState<"cost_per_km" | "cost_per_day">(
    "cost_per_km"
  );
  async function download(kind: "vehicles" | "expenses", query = params) {
    setDownloading(true);
    setDownloadError("");
    try {
      const filters = new URLSearchParams(query);
      filters.set("kind", kind);
      filters.delete("page");
      const response = await apiRequest(`${base}/export?${filters}`);
      if (!response.ok) throw await parseApiError(response);
      const url = URL.createObjectURL(await response.blob());
      const filename = response.headers.get("content-disposition")
        ?.match(/filename="(fleet-[a-z0-9-]+\.csv)"/i)?.[1];
      const a = document.createElement("a");
      a.href = url;
      a.download = filename ?? `fleet-${kind}.csv`;
      a.click();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (e) {
      setDownloadError(
        e instanceof Error ? e.message : copy.exportFailedTryAgain
      );
    } finally {
      setDownloading(false);
    }
  }
  function openRecords(title: string, additions: Record<string, string>) {
    setDownloadError("");
    const p = new URLSearchParams(params);
    Object.entries(additions).forEach(([k, v]) => p.set(k, v));
    setDrill({ title, params: p.toString() });
  }
  if (settings.isPending)
    return (
      <div className={styles.page} role="status">
        {copy.loadingReportingSettings}
      </div>
    );
  if (settings.error)
    return (
      <div className={styles.page} role="alert">
        {settings.error.message}
        <button onClick={() => settings.refetch()}>{copy.tryAgain}</button>
      </div>
    );
  if (!settings.data?.currency)
    return (
      <div className={styles.page}>
        <AnalyticsHeading />
        <p>
          {copy.aFleetAdminMustSelectTheFleetCurrency}
        </p>
        <a href="/settings">{copy.settings}</a>
      </div>
    );
  const r = report.data,
    money = (
      v: number | null,
      digits = settings.data?.currency === "MMK" ? 0 : 2
    ) =>
      v == null
        ? copy.unavailable
        : formatMoney(v, digits, r?.currency ?? settings.data?.currency ?? "MMK");
  const sorted = [...(r?.vehicles ?? [])].sort((a, b) => {
    const av = sort.key === "efficiency" ? a.efficiency.value : a[sort.key],
      bv = sort.key === "efficiency" ? b.efficiency.value : b[sort.key];
    if (av == null) return bv == null ? 0 : 1;
    if (bv == null) return -1;
    if (sort.key === "efficiency" && a.efficiency.group !== b.efficiency.group)
      return String(a.efficiency.group).localeCompare(
        String(b.efficiency.group)
      );
    return (
      (typeof av === "string"
        ? av.localeCompare(String(bv))
        : av - Number(bv)) * (sort.desc ? -1 : 1)
    );
  });
  const categories = Object.entries(r?.categories ?? {}).sort(
    (a, b) => b[1] - a[1]
  );
  const digits = r?.currency === "MMK" ? 0 : 2;
  // Service types are ranked, then folded to six slices plus an honest tail.
  // Unallocated is never folded: it is the part of maintenance spending that
  // has no line-item detail behind it.
  const serviceTypes = r?.service_types ?? {},
    serviceEntries = Object.entries(serviceTypes)
      .filter(([name]) => name !== UNALLOCATED)
      .sort((a, b) => b[1] - a[1]),
    otherServiceValue = serviceEntries
      .slice(6)
      .reduce((sum, [, value]) => sum + value, 0),
    unallocatedValue = serviceTypes[UNALLOCATED] ?? 0,
    serviceSlices: Slice[] = [
      ...serviceEntries.slice(0, 6).map(([name, value], index) => ({
        key: name,
        label: name,
        value,
        color: serviceColors[index] ?? "var(--chart-other)"
      })),
      ...(otherServiceValue > 0
        ? [
            {
              key: "other-service-types",
              label: copy.otherServiceTypes,
              value: otherServiceValue,
              color: "var(--chart-other)"
            }
          ]
        : []),
      ...(unallocatedValue > 0
        ? [
            {
              key: UNALLOCATED,
              label: copy.unallocated,
              value: unallocatedValue,
              color: "var(--text-tertiary)",
              detail: copy.manualOrMissingLineItems,
              unallocated: true
            }
          ]
        : [])
    ];
  // Expenses here mean everything the Maintenance and Cost overview reports do
  // not already own: fuel and maintenance are excluded on purpose.
  const expenseCategories = categories.filter(
      ([category]) => category !== "fuel" && category !== "maintenance"
    ),
    expenseSlices: Slice[] = expenseCategories.map(([category, value]) => ({
      key: category,
      label: label(category),
      value,
      color: categoryColor(category)
    })),
    expenseMonthValues =
      r?.months.map(month =>
        expenseCategories.reduce(
          (sum, [category]) => sum + (month.categories[category] ?? 0),
          0
        )
      ) ?? [],
    expenseCategoryList = expenseCategories.map(([category]) => category).join(",");
  const filtersChanged = JSON.stringify(draft) !== JSON.stringify(filter);
  const displayDate = (value: string) =>
    new Date(`${value}T00:00:00Z`).toLocaleDateString("en-GB", {
      day: "numeric",
      month: "short",
      year: "numeric",
      timeZone: "UTC"
    });
  return (
    <div className={styles.page}>
      <header className={styles.header}>
        <div>
          <AnalyticsHeading />
          <p>
            {copy.understandOperatingCostsCompareVehiclesAndInspectThe}
          </p>
        </div>
        <details className={styles.exportMenu}>
          <summary>{copy.exportCsv}</summary>
          <div className={styles.exports}>
            <button
              disabled={!r || downloading}
              onClick={() => download("vehicles")}
            >
              {copy.vehicleComparison}
            </button>
            <button
              disabled={!r || downloading}
              onClick={() => download("expenses")}
            >
              {copy.expenseSnapshotCsv}
            </button>
            {downloading && <p role="status">{copy.preparingExport}</p>}
          </div>
        </details>
      </header>
      {downloadError && !drill && (
        <p role="alert" className={styles.error}>
          {downloadError}
        </p>
      )}
      <form
        className={styles.filters}
        onSubmit={e => {
          e.preventDefault();
          setFilter(draft);
        }}
      >
        <label>
          {copy.period}
          <select
            value={draft.preset}
            onChange={e => setDraft({ ...draft, preset: e.target.value })}
          >
            <option value="this">{copy.thisMonth}</option>
            <option value="last">{copy.lastMonth}</option>
            <option value="last3">{copy.last3Months}</option>
            <option value="last12">{copy.last12Months}</option>
            <option value="custom">{copy.customRange}</option>
          </select>
        </label>
        {draft.preset === "custom" && (
          <>
            <label>
              {copy.from}
              <input
                type="date"
                value={draft.from}
                max={draft.to}
                required
                onChange={e => setDraft({ ...draft, from: e.target.value })}
              />
            </label>
            <label>
              {copy.to}
              <input
                type="date"
                value={draft.to}
                min={draft.from}
                max={today}
                required
                onChange={e => setDraft({ ...draft, to: e.target.value })}
              />
            </label>
          </>
        )}
        <details className={styles.vehicleFilter}>
          <summary>
            {draft.vehicles.length
              ? formatMessage(copy.vehiclesSelected, { length: String(draft.vehicles.length) })
              : copy.allVehicles}
          </summary>
          <div>
            <button
              type="button"
              onClick={() => setDraft({ ...draft, vehicles: [] })}
            >
              {copy.selectAllVehicles}
            </button>
            {r?.catalog.map(v => (
              <label className={styles.check} key={v.id}>
                <input
                  type="checkbox"
                  checked={draft.vehicles.includes(v.id)}
                  onChange={e =>
                    setDraft({
                      ...draft,
                      vehicles: e.target.checked
                        ? [...draft.vehicles, v.id]
                        : draft.vehicles.filter(id => id !== v.id)
                    })
                  }
                />
                {v.name} · {v.plate} ({lookupLabel(vehicleLabels.statuses, v.status) ?? v.status})
              </label>
            ))}
          </div>
        </details>
        <label className={styles.check}>
          <input
            type="checkbox"
            checked={draft.active}
            onChange={e => setDraft({ ...draft, active: e.target.checked })}
          />
          {copy.activeVehiclesOnly}
        </label>
        <button className={styles.primary} disabled={report.isFetching}>
          {report.isFetching ? copy.updating : copy.applyFilters}
        </button>
        {filtersChanged && (
          <span className={styles.pending} role="status">
            {copy.filtersNotYetApplied}
          </span>
        )}
      </form>
      <div className={styles.reportBar}>
        <p>
          {r
            ? `${displayDate(r.period.from)} – ${displayDate(r.period.to)}`
            : copy.preparingReport}
          <span>
            {settings.data.currency}{" "}{formatMessage(copy.kilometres, { timezone: String(settings.data.timezone ?? "") })}
          </span>
        </p>
        {admin && (
          <details className={styles.reportSettings}>
            <summary>{copy.reportSettings}</summary>
            <form
              onSubmit={e => {
                e.preventDefault();
                save.mutate();
              }}
            >
              <h2>{copy.reportingPreferences}</h2>
              <p>
                {formatMessage(copy.currency, { currency: String(settings.data.currency ?? "") })}{" "}
                <a href="/settings">{copy.manageOrganizationCurrency}</a>
              </p>
              <label>
                {copy.reportingTimezone}
                <input
                  value={timezone ?? settings.data.timezone}
                  onChange={e => {
                    setTimezone(e.target.value);
                    save.reset();
                  }}
                  required
                />
              </label>
              <button disabled={save.isPending}>
                {save.isPending ? copy.saving : copy.saveTimezone}
              </button>
              {save.error && <p role="alert">{save.error.message}</p>}
              {save.isSuccess && <p role="status">{copy.reportingTimezoneSaved}</p>}
            </form>
          </details>
        )}
      </div>
      {report.isPending && (
        <p role="status" className={styles.empty}>
          {copy.calculatingFleetCosts}
        </p>
      )}
      {report.error && (
        <p role="alert" className={styles.error}>
          {report.error.message}{" "}
          <button onClick={() => report.refetch()}>{copy.tryAgain}</button>
        </p>
      )}
      {r && (
        <>
          {r.warnings
            .filter(w => w.includes("other currencies"))
            .map(w => (
              <p key={w} role="status">
                {w}
              </p>
            ))}
          {r.period.to === r.today && (
            <p className={styles.partial}>
              {copy.currentPeriodIncludesAnIncompleteMonth}
            </p>
          )}

          <div className={styles.metrics}>
            <div>
              <span>{copy.recordedOperatingCosts}</span>
              <strong>{money(r.total_cost)}</strong>
              <Change value={r.changes.total_cost} />
            </div>
            <div>
              <span>{copy.recordedDistance}</span>
              <strong>
                {number(r.distance_km)}
                {r.distance_km == null ? "" : copy.km}
              </strong>
              <small>
                {r.vehicles.filter(v => v.distance_km != null).length}{" "}{copy.of}{" "}
                {r.vehicles.length}{" "}{copy.vehiclesWithMeasuredDistance}
              </small>
            </div>
            <div>
              <span>{copy.costPerKm}</span>
              <strong>{money(r.cost_per_km, 2)}</strong>
              <small>{copy.costsWithinMeasuredIntervals}</small>
              <Change value={r.changes.cost_per_km} />
            </div>
            <div>
              <span>{copy.costPerDay}</span>
              <strong>{money(r.cost_per_day, 2)}</strong>
              <small>{copy.elapsedCalendarDaysIncludingIdleDays}</small>
              <Change value={r.changes.cost_per_day} />
            </div>
          </div>
          {!r.vehicles.length && (
            <Card>
              <EmptyState title={copy.noVehiclesMatchTheseFilters} description={copy.selectAllVehiclesOrIncludeArchivedAndTransferred} />
            </Card>
          )}
          <nav className={styles.reportNav} aria-label={copy.analyticsReports}>
            {[
              { value: "costs", label: copy.costOverview },
              { value: "efficiency", label: copy.efficiency },
              { value: "vehicles", label: copy.vehicleComparison },
              { value: "maintenance", label: copy.maintenance },
              { value: "expense", label: copy.expenses }
            ].map(item => (
              <button
                key={item.value}
                aria-current={view === item.value ? "page" : undefined}
                onClick={() => setView(item.value)}
              >
                {item.label}
              </button>
            ))}
          </nav>
          {view === "costs" && (
            <>
              <div className={styles.chartGrid}>
                <Section
                  title={copy.monthlyOperatingCosts}
                  note="Select a month to inspect its expenses."
                >
                  <div className={styles.columns}>
                    {r.months.map(m => (
                      <button
                        key={m.month}
                        className={styles.column}
                        onClick={() =>
                          openRecords(monthLabel(m.month), {
                            from: m.from,
                            to: m.to
                          })
                        }
                        aria-label={formatMessage(copy.viewExpenses, { monthLabel: String(monthLabel(m.month)), money: String(money(
                          m.total_cost
                        )) })}
                      >
                        <span className={styles.barValue}>
                          {number(m.total_cost, r.currency === "MMK" ? 0 : 2)}
                        </span>
                        <span className={styles.barTrack}>
                          <span
                            className={styles.stack}
                            style={{
                              height: `${(m.total_cost /
                                Math.max(
                                  ...r.months.map(x => x.total_cost),
                                  1
                                )) *
                                100}%`
                            }}
                          >
                            {Object.entries(m.categories).map(([c, n]) => (
                              <span
                                key={c}
                                style={{
                                  background: categoryColor(c),
                                  height: `${(n / Math.max(m.total_cost, 1)) *
                                    100}%`
                                }}
                                title={`${label(c)}: ${money(n)}`}
                              />
                            ))}
                          </span>
                        </span>
                        <span>{monthLabel(m.month)}</span>
                      </button>
                    ))}
                  </div>
                  <div className={styles.chartLegend}>
                    {categories.map(([category]) => (
                      <span key={category}>
                        <i style={{ background: categoryColor(category) }} />
                        {label(category)}
                      </span>
                    ))}
                  </div>
                  <p className={styles.caption}>
                    {formatMessage(copy.actualRecordedCostsInPendingSubmissionsAreExcluded, { currency: String(r.currency ?? "") })}
                  </p>
                </Section>
                <Section
                  title={copy.costsByCategory}
                  note="Select a category to inspect its expenses."
                >
                  <Composition
                    slices={categories.map(([category, cost]) => ({
                      key: category,
                      label: label(category),
                      value: cost,
                      color: categoryColor(category)
                    }))}
                    centerLabel={formatMessage(copy.totalCost, { currency: String(r.currency) })}
                    formatValue={value => number(value, digits)}
                    money={money}
                    onSelect={slice =>
                      openRecords(slice.label, { category: slice.key })
                    }
                    empty="No recorded expenses in this period"
                  />
                </Section>
              </div>
            </>
          )}
          {view === "efficiency" && (
            <>
              <div className={styles.chartGrid}>
                <Section
                  title={copy.costOverTime}
                  note="Missing distance is shown as a gap, never zero."
                >
                  <div className={styles.tabs}>
                    <button
                      aria-pressed={trend === "cost_per_km"}
                      onClick={() => setTrend("cost_per_km")}
                    >
                      {copy.costPerKm}
                    </button>
                    <button
                      aria-pressed={trend === "cost_per_day"}
                      onClick={() => setTrend("cost_per_day")}
                    >
                      {copy.costPerDay}
                    </button>
                  </div>
                  <Trend
                    color={
                      trend === "cost_per_day"
                        ? "var(--chart-insurance)"
                        : "var(--chart-maintenance)"
                    }
                    values={r.months.map(m => m[trend])}
                    labels={r.months.map(m => monthLabel(m.month))}
                    unit={`${r.currency}/${
                      trend === "cost_per_km" ? "km" : "day"
                    }`}
                  />
                </Section>
                <Section
                  title={copy.fuelAndChargingEfficiency}
                  note="Weighted by measured distance. Fuel types stay separate."
                >
                  {r.efficiency.length ? (
                    r.efficiency.map(e => (
                      <div key={e.fuel}>
                        <div className={styles.efficiencyHeading}>
                          <strong>{label(e.fuel ?? "")}</strong>
                          <span>
                            {number(e.value, 2)} {e.unit}
                          </span>
                        </div>
                        <p className={styles.caption}>
                          {e.label}
                          {e.fuel === "electric"
                            ? copy.notBatteryConsumptionChargingLossesAndStateOf
                            : copy.partialFillsAreIncludedBetweenFullTanks}
                        </p>
                        <Trend
                          color={
                            e.fuel === "electric"
                              ? "var(--chart-parts)"
                              : "var(--chart-fuel)"
                          }
                          values={r.months.map(
                            m =>
                              m.efficiency.find(x => x.fuel === e.fuel)
                                ?.value ?? null
                          )}
                          labels={r.months.map(m => monthLabel(m.month))}
                          unit={e.unit ?? ""}
                        />
                      </div>
                    ))
                  ) : (
                    <EmptyState
                      title={copy.noCompleteEfficiencyIntervalsYet}
                      description={copy.recordTwoFullTanksWithOdometerReadingsOr}
                    />
                  )}
                  <p className={styles.caption}>
                    {copy.plugInHybridsUseCombinedEnergyCostPer}
                  </p>
                </Section>
              </div>
            </>
          )}
          {view === "vehicles" && (
            <>
              <Section
                title={copy.vehicleComparison}
                note="Select a vehicle for its expenses. Unavailable values do not rank as zero."
              >
                <div className={styles.tableWrap}>
                  <table>
                    <thead>
                      <tr>
                        {[
                          ["name", copy.vehicle],
                          ["total_cost", copy.operatingCosts],
                          ["distance_km", copy.recordedKm],
                          ["cost_per_km", copy.costKm],
                          ["cost_per_day", copy.costDay],
                          ["efficiency", copy.efficiency]
                        ].map(([key, title]) => (
                          <th
                            key={key}
                            aria-sort={
                              sort.key === key
                                ? sort.desc
                                  ? "descending"
                                  : "ascending"
                                : "none"
                            }
                          >
                            <button
                              onClick={() =>
                                setSort({
                                  key: key as typeof sort.key,
                                  desc: sort.key === key ? !sort.desc : false
                                })
                              }
                            >
                              {title}
                              {sort.key === key
                                ? sort.desc
                                  ? " ↓"
                                  : " ↑"
                                : ""}
                            </button>
                          </th>
                        ))}
                        <th>{copy.coverage}</th>
                      </tr>
                    </thead>
                    <tbody>
                      {sorted.map(v => (
                        <tr key={v.id}>
                          <td>
                            <button
                              className={styles.vehicleLink}
                              onClick={() =>
                                openRecords(v.name, { vehicles: v.id })
                              }
                            >
                              {v.name}
                            </button>
                            <small>
                              {v.plate} · {lookupLabel(vehicleLabels.statuses, v.status) ?? v.status}
                            </small>
                          </td>
                          <td>{money(v.total_cost)}</td>
                          <td>{number(v.distance_km)}</td>
                          <td>{money(v.cost_per_km, 2)}</td>
                          <td>{money(v.cost_per_day, 2)}</td>
                          <td>
                            {v.fuel === "hybrid_plugin" ? (
                              <>
                                <span>
                                  {money(v.energy_cost_per_km, 2)}{" "}{copy.km2}
                                </span>
                                <small>
                                  {formatMessage(copy.combinedEnergyFuel, { money: String(money(v.liquid_cost) ?? "") })}{" "}
                                  {formatMessage(copy.charging, { money: String(money(v.electric_cost) ?? "") })}
                                  {v.unclassified_energy_cost > 0
                                    ? formatMessage(copy.unclassifiedEnergy, { money: String(money(
                                        v.unclassified_energy_cost
                                      )) })
                                    : ""}
                                </small>
                              </>
                            ) : (
                              <>
                                {number(v.efficiency.value, 2)}
                                <small>
                                  {v.efficiency.value == null
                                    ? v.efficiency.label
                                    : `${v.efficiency.unit} · ${label(
                                        v.efficiency.group ?? ""
                                      )}`}
                                </small>
                              </>
                            )}
                          </td>
                          <td>
                            <span>{v.coverage ?? copy.complete}</span>
                            {v.measured_from && (
                              <small>
                                {v.measured_from} – {v.measured_to}
                              </small>
                            )}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </Section>
            </>
          )}
          {view === "maintenance" && (
            <div className={styles.chartGrid}>
              <Section
                title={copy.monthlyMaintenanceCost}
                note="Select a month to inspect its maintenance expenses."
              >
                <ScopedBars
                  months={r.months}
                  values={r.months.map(
                    month => month.categories.maintenance ?? 0
                  )}
                  color="var(--chart-maintenance)"
                  formatValue={value => number(value, digits)}
                  ariaLabel={(month, value) =>
                    formatMessage(copy.viewMaintenanceExpenses, { monthLabel: String(monthLabel(
                      month
                    )), money: String(money(value)) })
                  }
                  onSelect={month =>
                    openRecords(monthLabel(month.month), {
                      from: month.from,
                      to: month.to,
                      category: "maintenance"
                    })
                  }
                  empty="No maintenance costs in this period"
                />
                <p className={styles.caption}>
                  {copy.serviceRecordsAndManuallyEnteredMaintenanceExpenses}
                </p>
              </Section>
              <Section
                title={copy.costByServiceType}
                note="Line items captured from service records. Unallocated covers manual costs and missing line items."
              >
                <Composition
                  slices={serviceSlices}
                  centerLabel={formatMessage(copy.maintenance2, { currency: String(r.currency) })}
                  formatValue={value => number(value, digits)}
                  money={money}
                  empty="No maintenance costs in this period"
                />
              </Section>
            </div>
          )}
          {view === "expense" && (
            <div className={styles.chartGrid}>
              <Section
                title={copy.monthlyExpenseCost}
                note="Select a month to inspect these expenses."
              >
                <ScopedBars
                  months={r.months}
                  values={expenseMonthValues}
                  color="var(--chart-insurance)"
                  formatValue={value => number(value, digits)}
                  ariaLabel={(month, value) =>
                    formatMessage(copy.viewExpenses, { monthLabel: String(monthLabel(month)), money: String(money(value)) })
                  }
                  onSelect={month =>
                    openRecords(monthLabel(month.month), {
                      from: month.from,
                      to: month.to,
                      categories: expenseCategoryList
                    })
                  }
                  empty="No other expenses in this period"
                />
                <p className={styles.caption}>
                  {copy.excludesFuelAndMaintenanceWhichAreReportedIn}
                </p>
              </Section>
              <Section
                title={copy.costByCategory}
                note="Select a category to inspect its expenses."
              >
                <Composition
                  slices={expenseSlices}
                  centerLabel={formatMessage(copy.otherExpenses, { currency: String(r.currency) })}
                  formatValue={value => number(value, digits)}
                  money={money}
                  onSelect={slice =>
                    openRecords(slice.label, { category: slice.key })
                  }
                  empty="No other expenses in this period"
                />
              </Section>
            </div>
          )}
          <details className={styles.methods}>
            <summary>{copy.calculationNotesAndDataCoverage}</summary>
            <p>
              {copy.operatingCostsIncludeOnlyExpensesRecordedInThe}
            </p>
            <p>
              {formatMessage(copy.comparisonPeriodTo, { from: String(r.previous_period.from ?? "") })}{" "}
              {r.previous_period.to}{copy.changesAreUnavailableWhenTheBaselineIsZero}
            </p>
            {r.warnings.map(w => (
              <p key={w}>{w}</p>
            ))}
          </details>
        </>
      )}
      {drill && (
        <Records
          base={base}
          selection={drill}
          currency={settings.data.currency}
          onClose={() => { setDrill(null); setDownloadError(""); }}
          onExport={() => download("expenses", drill.params)}
          downloading={downloading}
          downloadError={downloadError}
        />
      )}
    </div>
  );
}
function Records({
  base,
  selection,
  currency,
  onClose,
  onExport,
  downloading,
  downloadError
}: {
  base: string;
  selection: { title: string; params: string };
  currency: string;
  onClose: () => void;
  onExport: () => void;
  downloading: boolean;
  downloadError: string;
}) {
  const copy = useFleetCopy("analytics");
  const number = (value: number | null, digits?: number) => formatNumber(copy.unavailable, value, digits);
  const label = (value: string) => lookupLabel(copy.recordLabels, value) ?? readable(value);
  const dialog = useRef<HTMLDialogElement>(null),
    [page, setPage] = useState(1),
    [detail, setDetail] = useState<AnalyticsExpense | null>(null);
  useEffect(() => {
    dialog.current?.showModal();
  }, []);
  const rows = useQuery({
    queryKey: ["analytics-records", base, selection.params, page],
    queryFn: () =>
      apiGet<{ total: number; items: AnalyticsExpense[] }>(
        `${base}/records?${selection.params}&page=${page}`
      )
  });
  return (
    <dialog
      ref={dialog}
      className={styles.dialog}
      aria-labelledby="expense-records-title"
      onCancel={onClose}
    >
      <header>
        <div>
          <h2 id="expense-records-title">{selection.title}</h2>
          <p>{formatMessage(copy.originalRecordedAmountsTotalsIncludeOnly, { currency: String(currency ?? "") })}</p>
        </div>
        <button onClick={onClose} aria-label={copy.closeExpenseRecords}>
          {copy.close}
        </button>
      </header>
      <button disabled={downloading} onClick={onExport}>
        {copy.exportFilteredExpensesCsv}
      </button>
      <p>{copy.replacePreviousExportsForTheSameFiltersWhen}</p>
      {downloadError && <p role="alert">{downloadError}</p>}
      {rows.isPending && <p role="status">{copy.loadingRecords}</p>}
      {rows.error && <p role="alert">{rows.error.message}</p>}
      {detail ? (
        <section className={styles.detail}>
          <button onClick={() => setDetail(null)}>{copy.backToExpenses}</button>
          <h3>{detail.description}</h3>
          <dl>
            {Object.entries({
              Date: detail.date,
              Vehicle: detail.vehicle,
              [copy.category]: label(detail.category),
              [copy.amount]: `${number(detail.amount, 20)} ${detail.currency}`,
              [copy.enteredBy]: detail.entered_by,
              [copy.recordType]: detail.source_kind
                ? label(detail.source_kind)
                : copy.expense,
              ...(detail.detail
                ? Object.fromEntries(
                    Object.entries(detail.detail)
                      .filter(([k]) =>
                        [
                          "logged_on",
                          "serviced_on",
                          "odometer",
                          "fuel_type_name",
                          "amount",
                          "unit",
                          "fill_status",
                          "notes",
                          "cost"
                        ].includes(k)
                      )
                      .map(([k, v]) => [
                        k === "amount" ? copy.quantity : label(k),
                        k === "cost"
                          ? `${number(Number(v), 20)} ${detail.currency}`
                          : k === "amount"
                          ? `${number(Number(v), 2)} ${detail.detail?.unit ??
                              ""}`
                          : k === "odometer"
                          ? `${number(v == null ? null : Number(v))} ${detail
                              .detail?.odometer_unit ?? ""}`
                          : v
                      ])
                  )
                : {})
            }).map(([k, v]) => (
              <div key={k}>
                <dt>{k}</dt>
                <dd>{String(v ?? copy.notRecorded)}</dd>
              </div>
            ))}
          </dl>
        </section>
      ) : (
        <>
          <div className={styles.tableWrap}>
            <table>
              <thead>
                <tr>
                  <th>{copy.date}</th>
                  <th>{copy.vehicle}</th>
                  <th>{copy.categoryDescription}</th>
                  <th>{copy.amount}</th>
                  <th>{copy.enteredBy}</th>
                  <th>{copy.details}</th>
                </tr>
              </thead>
              <tbody>
                {rows.data?.items.map(r => (
                  <tr key={r.id}>
                    <td>{r.date}</td>
                    <td>{r.vehicle}</td>
                    <td>
                      {label(r.category)}
                      <small>{r.description}</small>
                    </td>
                    <td>
                      {number(r.amount, 20)} {r.currency}
                      {!r.included_in_total && (
                        <small>{copy.excludedFromTotals}</small>
                      )}
                    </td>
                    <td>{r.entered_by}</td>
                    <td>
                      <button onClick={() => setDetail(r)}>{copy.viewRecord}</button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {rows.data?.total === 0 && (
            <EmptyState title={copy.noExpensesMatchThisSelection} description={copy.tryADifferentDateRangeVehicleOrCategory} />
          )}
          <footer>
            <button disabled={page === 1} onClick={() => setPage(page - 1)}>
              {copy.previous}
            </button>
            <span>
              {formatMessage(copy.page, { page: String(page ?? "") })}{" "}{rows.data?.total ?? 0}{" "}{copy.records}
            </span>
            <button
              disabled={!rows.data || page * 50 >= rows.data.total}
              onClick={() => setPage(page + 1)}
            >
              {copy.next}
            </button>
          </footer>
        </>
      )}
    </dialog>
  );
}
