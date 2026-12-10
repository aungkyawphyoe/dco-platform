# Fuel Module

## Overview

Fuel is per-vehicle **refuel** and **charge** logging, plus an account **Fuel Types** catalog. Petrol and hybrid plugin vehicles use the Refuel form. Electric vehicles use the Charge form. This is not a fuel *expense* (money-only category) and it is not an efficiency / MPG module.

Source of truth: `product/production-scope.md`.

**14 November 2026 update:** Add/Edit Refuel requires an odometer reading and shows the current recorded mileage beneath it. Charge also requires battery percentage after charging (0–100). Historical missing readings remain unknown. Fuel selection uses stored catalog IDs; default types use account-scoped UUID v5 IDs shared by mobile and server. The form does not create types or expose a Fuel Types toolbar action. Liquid fill status remains available.

Liquid defaults: 95 Octane gasoline (petrol), 92 Octane gasoline (petrol), Diesel, Premium Diesel, CNG, LPG. Electric defaults: Electric (Fast), Electric (Slow). Existing Petrol and Electricity/Electric history is renamed to 95 Octane gasoline (petrol) and Electric (Fast), retaining record IDs and pending changes.

**As built (28 Aug 2026): Done.** `petrol` / `hybrid_plugin` → Refuel only; `electric` → Charge. Status index: `product/frd/README.md`.

## Estimated next refuel

The [estimated refuel alert](offline-vehicle-alerts.md#2-estimated-next-refuel) uses recent consistent full fill-up logs. Saving a new fill-up clears the previous estimate. Its Notifications row shows the vehicle and estimated refill date. The phone alert opens Add refuel.

## Saved Places

**Status** · Planned with the [shared Places picker](trips.md#saved-places).

Add an optional **Place** to the existing Refuel and Charge forms for Personal and Fleet. Use the active account's Places list to select or clear a station or charging site. Show the recorded name in fuel log details when present. Existing logs can keep an empty place.

---

# Objectives

- Let the owner log date, fuel type, amount, and cost
- Show those logs for the active vehicle with filters
- Keep reusable fuel type names in a catalog

---

# In Scope

- Quick Action **Refuel** (petrol / hybrid plugin) or **Charge** (electric), placed before Parts
- List of logs for the active vehicle, newest first
- Filters: fuel type, all dates / this month
- Refuel form (liquid types, amount in L or gal)
- Charge form (electric types, amount in kWh)
- Fuel Types catalog: add / edit name, kind (liquid / electric), unit
- Seed missing default catalog entries using stable IDs; retain existing selections.
- Required **odometer** on the log form (add + edit) in the vehicle's `mileage_unit` — feeds `stats.md`; see that FRD for validation and mileage-bump rules

# Out of Scope

- Displaying efficiency / MPG / kWh-per-distance KPIs here (they live in `stats.md`)
- Cost per litre/kWh
- Receipt OCR
- Auto-creating an expense from a fuel log
- Mixing fuel logs into Dashboard Recent Activity
- Deleting types or logs in this slice

---

# User Stories

### US-FUL-001

As a car owner, I want to track my fuel use and cost.

### US-FUL-002

As a car owner, I want to see the added list with filters.

### US-FUL-003

As a car owner, I want predefined fuel types I can reuse on logs.

---

# Functional Requirements

## Vehicle split

| Vehicle `fuel_type` | Form | Catalog kinds | Amount unit |
|---------------------|------|---------------|-------------|
| `petrol`, `hybrid_plugin` | Refuel | Liquid | L or gal (from the selected type) |
| `electric` | Charge | Electric | kWh |

## List

- Active vehicle only
- Title matches the form (Refuel or Charge)
- Row: date, fuel type name, amount + unit, cost
- Tap → edit
- Empty: add CTA
- Filters do not hide the add action
- App bar opens Fuel Types

## Add / edit log

Required: date (not in the future), fuel type (from matching catalog kinds), amount (> 0), cost (≥ 0).  
Optional: odometer (≥ vehicle mileage; bumps `vehicles.mileage` if higher — mirrors the service-odometer rule; details in `stats.md`).  
Type name and unit are snapshotted on the log so later catalog edits do not rewrite history.

## Fuel Types

- Account catalog (shared across the owner's vehicles)
- Unique name per account, case-insensitive
- Kind: Liquid (Refuel) or Electric (Charge)
- Unit: Liquid `L` or `gal`; Electric `kWh`

---

# Business Rules

- Hybrid plugin is treated as an engine car (Refuel only)
- A log's catalog type must match the form kind
- Dashboard totals still read **expenses only**, not fuel log costs
- Expense category `fuel` remains money-only and is not this module

---

# Validation Rules

- Fuel type name required, max 40
- Amount > 0, max 100000
- Cost ≥ 0
- Date required, not in the future
- Odometer optional; ≥ 0 and ≥ active vehicle mileage when present (unit = vehicle `mileage_unit`)

---

# Analytics

`fuel_type_added`, `fuel_type_updated`, `fuel_log_added`, `fuel_log_updated`

---

# Dependencies

Garage (active vehicle and vehicle fuel type)

Charge forms use a two-handle battery range picker. New charge logs require before and after readings from 0–100%, in ascending order. Existing logs keep unknown before readings until edited with a selected value. Matching after-charge readings continue to anchor EV efficiency cycles.
