# Audit capture inventory

The [release plan](audit-log-plan.md) covers all five stages. This inventory covers AL1 and AL2. Caller names below refer to [backend modules](../backend/src/modules/). The final table in [migration 0003](../backend/drizzle/migrations/0003_audit_log.sql) gives the exact field allowlist for each table. The field groups below summarize what readers can see.

## Capture rules

The [request context](../backend/src/db/audit-context.ts) supplies the actor, surface and operation ID. A request can change several items. Each committed row gets its own event, except when one vehicle edit changes both its fleet link and its profile. A new fleet vehicle first appears when the fleet link is created. An operation ID groups related writes and carries no permission to read them.

A row ID in the retry column means the underlying write must reuse the item identity and preserve its state to avoid another event. Endpoints that create a new ID on each call can create another business item. Only explicit receipts or request keys provide replay guarantees. An unchanged row, a metadata-only edit such as a revision bump, and a rolled-back transaction add no event. A submitted batch records only committed items and actual review decisions. A change confined to protected fields reports hidden values.

## Platform

| Caller | Tables and actions | Displayable fields | Retry identity |
| --- | --- | --- | --- |
| admin | `users`, `partners`, `workshop_members` create, edit, change access, deactivate, reactivate, link or remove | Username, role, status, plan, access flags, partner name and type, membership IDs | User, partner or link ID |
| admin | `organizations` create, edit, activate, suspend or archive | Name, type, plan, status, billing migration flag and currency | Organization ID |
| admin, pricing, mobile-releases | `plans` publish, `mobile_releases` publish or withdraw, `maintenance_catalog` edit global templates | Prices and limits, platform, version, build, template name, intervals and class | Plan ID, release platform, template ID |
| currency, promotions | `operational_currency_control` change, `promotions` create or disable | Enabled state, offer name, kind, plan, duration, deadline and capacity | Singleton or promotion ID |
| subscriptions | `subscription_terms` create, correct, renew or revoke, plus affected account or organization changes | Target label, plan, dates, source and revocation | Creation request UUID plus fingerprint, then term ID |
| apple-billing, play-billing, reconciliation scripts | `apple_subscriptions`, `play_subscriptions` integration or system changes | Account label, plan, state, expiry, renewal and acknowledgement flags | Store transaction or purchase token stays private. The event uses the account ID |
| handover, legacy-reconciliation | Privileged `vehicle_handovers` correction or legacy transfer reconciliation | Organization label and correction status or transfer ID | Handover or transfer ID |

A platform status transition also creates a separate fleet event. Its only actor is **System admin**. It has the organization and status transition, with no staff ID, operation ID, internal reason or cross-portal link. Admin corrections and cleanup of fleet rows stay outside Fleet.

## Fleet

| Caller | Tables and actions | Displayable fields | Retry identity |
| --- | --- | --- | --- |
| fleet, fleet-operations, currency | `organizations` settings, `organization_members` add, edit, change role or deactivate, `organization_workshops` link or unlink | Threshold mode and value, currency, role, status, permission flags, workshop label | Organization, membership or link ID |
| fleet, licenses, profile | `driving_licenses` create, edit or remove for an active fleet driver | Affected username and hidden change indicator. No license number or date | Driver user ID |
| erp | `erp_connections` create or revoke, `erp_keys` issue, rotate or retire | Connection name, expiry and revocation dates | Connection and key IDs |
| fleet, fleet-operations, vehicles | `organization_vehicles`, `vehicles`, `vehicle_import_jobs`, `driver_assignments` register, import, edit, assign, unassign or remove | Vehicle profile, plate, mileage, purchase values and units, lifecycle, assignment, import status and counts | Vehicle, job or assignment ID. Imported rows share the request operation |
| handover, fleet-operations | `vehicle_handovers` draft, review, complete or cancel, `transferred_vehicles` transfer or revert | Status, sale date, mileage, warranty choice, review revision and transfer dates | Handover ID and revision, transfer ID. Completion can return the saved result |
| fleet, fleet-operations | `maintenance_catalog`, `inspection_templates`, `inspections` create, edit, archive or complete | Template name, intervals, class, inspection type, status and dates | Template or inspection ID |
| fleet, fleet-incidents | `work_orders`, `fleet_incidents`, `fleet_incident_work_orders` report, assign, link, edit, close, reopen or complete | Status, category, severity, urgency, assignee, odometer, cost, currency, event and closure dates, link IDs | Report ID and fingerprint, work order ID or incident/repair pair |
| fleet-agreements | `fleet_agreements`, `fleet_agreement_terms`, `fleet_agreement_term_vehicles` create, renew, amend, reassign, link or archive | Kind, responsible member, term number and dates, reminder lead, vehicle link | Agreement ID, agreement/term number or term/vehicle pair |
| fleet-trips, organization-sync | `trips`, `trip_amendments`, `trip_expense_links` record, complete, amend, void, link or unlink | Dates, odometer and unit, billable flag, void date, trip and source IDs | Trip or amendment ID, source kind and ID |
| fleet-routes | `route_templates`, `route_runs`, `route_events` create, schedule, change state or archive | Archive flag, driver, state and times | Template, run or event ID |
| owner, fleet-operations, organization-sync | `documents`, `document_links` add, edit, link or remove | Name, category, expiry and record IDs | Document or link ID |
| owner, fleet-operations, organization-sync | `fuel_types`, `fuel_logs`, `expenses`, `expense_parts` add, edit or remove | Fuel kind, unit, quantity, battery, amount, currency, category, date, odometer and part references | Type, log, expense or part link ID |
| fleet, owner, fleet-operations, organization-sync | `service_records`, `service_record_items`, `service_record_parts`, `parts`, `plan_items` create, edit, schedule or remove, including workshop service | Service date, odometer, cost and currency, line and part labels, intervals, due and warning limits | Record, item, part or plan ID |
| fleet-operations, handover | `warranty_templates`, `warranty_template_workshops`, `vehicle_warranties` create, link, edit, expire or remove | Template, duration, distance limit, partner, status, sale and end dates and readings | Template, link or warranty ID |
| organization-sync, owner, late-write-review | `organization_reviews` submit, accept or reject. An applied record produces its own event | Review status and validated reference to the affected item | Mobile operation UUID, actor, organization and fingerprint |

For sync-supported records the mobile operation UUID and fingerprint also protect retry of the underlying item. A review can exist before the business change. A rejected request without a saved review adds nothing.

Vehicle records follow their ownership period. Document links, expense parts and service lines inherit the parent's period. Missing period evidence permits only an untransferred legacy baseline. A current vehicle label is used only within the same fleet. A transfer can use its own saved name and plate. A former owner cannot see later personal garage work.

## Explicit boundaries

- Password reset, invitation resend and legacy reconciliation use reviewed action records. The legacy mapping in migration 0003 preserves original item histories, accepts only known actions with validated targets and requires an explicit organization for fleet history. Older rows with missing evidence retain null fields. The feed reads snapshot version 1.
- Personal signup, profile edits, purchases, gift redemption, garage sharing and private vehicle activity stay outside both feeds. Authentication, tokens, payment references, passwords, credentials, raw request bodies, notes, media contents, location tracks and individual GPS points stay out of snapshots.
- ERP export reads, bookkeeping, sync receipts, issue submission receipts, ownership indexes, analytics, schedules, reminder delivery, handover delivery queues and cleanup jobs have no independent business event. An attached incident photo belongs to the incident report. An import failure can change the job status without creating a vehicle.
- Direct database maintenance without application audit context is outside this capture path. Add an explicit trusted context before introducing a new business writer. Review new table registrations and fields alongside changes to this inventory.

## Verification

The [trigger matrix](../backend/test/audit-inventory.test.ts) checks every registered table, field name, insert, update, repeated save and delete against migrated column types in an isolated schema. It exercises both scopes for shared tables and checks that correction cleanup cannot leak into Fleet. It does not simulate each HTTP route or its constraints. The [capture tests](../backend/test/audit-capture.test.ts) use real migrated tables for legacy records, transaction rollback, role and vehicle snapshots, status isolation, driver credentials and a change after transfer. The [flow tests](../backend/test/audit-flow.test.ts) exercise authenticated requests and mobile replay.
