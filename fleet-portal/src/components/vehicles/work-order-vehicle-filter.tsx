"use client";

import { useFleetCopy } from "@/i18n/context";
import { useEffect, useId, useRef, useState } from "react";
import type { FleetVehicle } from "@/lib/api/types";

export function WorkOrderVehicleFilter({
  vehicles,
  selectedId,
  loading,
  failed,
  onSelect,
}: {
  vehicles: FleetVehicle[];
  selectedId: string | null;
  loading: boolean;
  failed: boolean;
  onSelect: (id: string | null) => void;
}) {
  const copy = useFleetCopy("workOrderVehicleFilter");
  const [open, setOpen] = useState(false);
  const [search, setSearch] = useState("");
  const panelId = useId();
  const trigger = useRef<HTMLButtonElement>(null);
  const searchInput = useRef<HTMLInputElement>(null);
  const selected = vehicles.find((vehicle) => vehicle.id === selectedId);
  const query = search.trim().toLowerCase();
  const matches = vehicles.filter((vehicle) =>
    [vehicle.name, vehicle.license_plate].some((value) => value?.toLowerCase().includes(query)),
  );

  useEffect(() => {
    if (open) searchInput.current?.focus();
  }, [open]);

  function choose(id: string | null) {
    trigger.current?.focus();
    setOpen(false);
    onSelect(id);
  }

  const optionClass = "flex min-h-10 w-full items-center gap-3 rounded-sm px-3 py-2 text-left text-sm text-ink hover:bg-skeleton focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus aria-pressed:bg-panel";

  return (
    <div
      className="relative w-64 max-w-full"
      onBlur={(event) => {
        if (!event.currentTarget.contains(event.relatedTarget)) setOpen(false);
      }}
      onKeyDown={(event) => {
        if (event.key === "Escape" && open) {
          event.preventDefault();
          trigger.current?.focus();
          setOpen(false);
        }
      }}
    >
      <button
        ref={trigger}
        type="button"
        className="flex h-11 w-full items-center gap-2 rounded-md border border-line-strong bg-card px-3 text-left font-display text-ink hover:bg-skeleton focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus"
        aria-expanded={open}
        aria-controls={panelId}
        onClick={() => {
          setSearch("");
          setOpen(!open);
        }}
      >
        <span className="sr-only">{copy.vehicleFilter}</span>
        <span className="min-w-0 truncate">{selected?.name ?? (selectedId ? copy.selectedVehicle : copy.allVehicles)}</span>
        {selected?.license_plate && <span className="shrink-0 font-mono text-xs text-ink-caption">{selected.license_plate}</span>}
        <span aria-hidden="true" className="ml-auto size-2 shrink-0 -translate-y-0.5 rotate-45 border-r border-b border-current" />
      </button>
      <div
        id={panelId}
        hidden={!open}
        className="absolute left-0 top-full z-20 mt-2 w-full rounded-md border border-line-strong bg-card p-2 shadow-md sm:right-0 sm:left-auto sm:w-80"
      >
        <input
          ref={searchInput}
          aria-label={copy.searchByVehicleNameOrPlate}
          placeholder={copy.searchByNameOrPlate}
          type="search"
          className="h-11 w-full rounded-md border border-line-strong bg-field px-3 text-sm text-ink placeholder:text-ink-faint focus:outline-none focus:ring-2 focus:ring-focus"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
        />
        <div className="mt-2 max-h-60 overflow-y-auto">
          <button type="button" className={optionClass} aria-pressed={!selectedId} onClick={() => choose(null)}>
            {copy.allVehicles}
          </button>
          {matches.map((vehicle) => (
            <button key={vehicle.id} type="button" className={optionClass} aria-pressed={selectedId === vehicle.id} onClick={() => choose(vehicle.id)}>
              <span className="min-w-0 flex-1 break-words">{vehicle.name}</span>
              {vehicle.license_plate && <span className="shrink-0 font-mono text-xs text-ink-caption">{vehicle.license_plate}</span>}
            </button>
          ))}
          {matches.length === 0 && (
            <p className="px-3 py-2 text-sm text-ink-caption" role="status">
              {loading ? copy.loadingVehicles : failed ? copy.couldNotLoadVehicles : copy.noMatchingVehicles}
            </p>
          )}
        </div>
      </div>
    </div>
  );
}
