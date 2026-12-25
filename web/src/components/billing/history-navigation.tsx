"use client";

export function HistoryNavigation<Value extends string>({
  label,
  options,
  value,
  onChange,
}: {
  label: string;
  options: readonly { value: Value; label: string }[];
  value: Value;
  onChange: (value: Value) => void;
}) {
  return (
    <nav aria-label={label} className="flex flex-wrap gap-x-6 gap-y-3 border-b border-line">
      {options.map(option => (
        <button
          key={option.value}
          type="button"
          aria-current={value === option.value ? "page" : undefined}
          onClick={() => onChange(option.value)}
          className={`border-b-2 px-1 pb-3 font-display text-sm font-semibold focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-focus ${
            value === option.value
              ? "border-ink text-ink"
              : "border-transparent text-ink-caption hover:text-ink"
          }`}
        >
          {option.label}
        </button>
      ))}
    </nav>
  );
}
