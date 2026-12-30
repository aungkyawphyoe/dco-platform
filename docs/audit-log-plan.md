# Audit Log implementation plan

Add a read-only Audit Log to Admin and Fleet Portal. System admins investigate platform changes. Fleet admins trace changes within their organization across clients. See the [entry specification](audit-log.md).

AL1 through AL5 are implemented locally. Both portal interactions have product approval. Preserve existing and new entries until a separate retention policy is approved.

## Local verification

- [Migration 0003](../backend/drizzle/migrations/0003_audit_log.sql) defines the trigger inventory, safe fields, and legacy action mapping. [Request context](../backend/src/db/audit-context.ts) assigns the actor and operation. The database writes each snapshot in the same transaction as its business row. Legacy item histories keep their original payloads. The new feed excludes duplicate rows.
- [Capture tests](../backend/test/audit-capture.test.ts), [request tests](../backend/test/audit-flow.test.ts), and [read API tests](../backend/test/audit-api.test.ts) cover rollback, replay, authorization, historical labels, and redaction. Run `npm test -- test/audit-api.test.ts test/audit-capture.test.ts test/audit-flow.test.ts test/migrations.test.ts` in `backend/`.
- The [capture inventory](audit-inventory.md) maps callers, fields, scopes and retry behavior. The [matrix](../backend/test/audit-inventory.test.ts) exercises all 52 registered tables with migrated column types. It checks trigger behavior independently of HTTP validation.
- The [PostgreSQL test](../backend/test/audit-postgres.test.ts) uses an isolated schema on a disposable database. Set `AUDIT_TEST_DATABASE_URL` before running it. It exercises a partial CSV import, a mixed mobile batch and replay, a concurrent Google Play purchase with a simulated provider, rollback on storage failure and a vehicle reassigned between fleets. The transfer fixture changes ownership directly in the database.
- The backend build passed. All 225 tests passed with the audit and currency database URLs configured. Portal auth passed 33 tests. The suite skips the Admin-only localhost check in Fleet.
- The [browser regression](../packages/ui/test/audit.browser.mjs) uses Chrome and Playwright Core. Run `node --test packages/ui/test/audit.browser.mjs` with `CHROME_PATH` set and `playwright-core` resolvable through Fleet or `NODE_PATH`. It covers late responses, retained rows on retry, lost access, focus, related changes, translated filters and a 360 px viewport.
- Chrome exercised both production builds. A second session changed an account role. Refresh revealed it. A driver created a repair through the mobile API and a fleet admin changed its status. The detail sheet linked both changes. Two organizations and a manager account verified denial. With currency unset, the currency form appeared only in Settings.
- Chrome p95 click-to-detail times were 65.5 ms in Admin and 72.1 ms in Fleet. The corresponding subscription and work-order history views on trunk took 42.7 and 106.0 ms. Each run used 10 warm-ups and 100 timed opens. The older screens reused cached data. Audit fetched detail each time.
- Both Next.js builds, Admin lint, changed Fleet TypeScript lint, six shared UI tests, four localization tests, three route tests and two inbox tests passed. Full Fleet lint reports one existing CommonJS import in `fleet-portal/repair-font-loader.cjs` at line 1.
- PostgreSQL 16 benchmarks used matched copies of 100,000 synthetic events, a local HTTP client and 10 warm-up requests. The initial five pairs each timed 100 requests. Repair history stayed within budget in all five. Work-order update p95 exceeded 120% of trunk in two pairs (5.32 vs 4.01 ms and 6.19 vs 4.54 ms). Median p95 was 4.40 vs 4.01 ms. The longest audit query p95 was 70.47 ms.
- A longer run timed 500 requests per operation on fresh copies. Repair history p95 was 12.46 ms against 11.49 ms on trunk. Work-order updates took 3.70 ms against 5.41 ms. Filtered first page, deep page and detail took 1.94, 1.91 and 2.99 ms. The longer run passed all budgets. The short update samples varied enough that these results should not be used to predict production throughput.
- Before rollout, apply migration 0003 with the migration role before releasing the API. No deployment has taken place.

| Order | Base | Change | Files in scope |
| --- | --- | --- | --- |
| AL1 | Trunk | Define event storage and safe fields | `backend/src/db/schema.ts`, `backend/drizzle/migrations/`, `backend/src/lib/audit*`, `backend/test/` |
| AL2 | AL1 | Capture successful changes | `backend/src/modules/`, `backend/src/lib/`, `backend/test/` |
| AL3 | AL2 | Serve scoped history | `backend/src/app.ts`, `backend/src/modules/audit*.ts`, `backend/test/`, generated API types |
| AL4 | AL3 | Build Admin list and shared detail sheet | `web/src/`, `packages/ui/components/`, Admin tests |
| AL5 | AL4 | Add Fleet Portal and its guide | `fleet-portal/src/`, Fleet tests, `docs/fleet-portal-user-guides.md` |

Only AL1 starts from trunk. AL5 reuses AL4's sheet. Product review is complete for both interactions.

## Verification rules

Use a separate worktree for each change. Run the live checks against a local API and PostgreSQL with two synthetic fleets. Run browser checks with the real portals. Record the trunk baseline first on the same machine and fixture. Repeat each probe 100 times after warm-up. The thresholds below are acceptance limits. For new routes and pages, record the closest existing history view as context. Apply the absolute budget to the new operation.

## AL1. Store one event per changed item

- [x] Start from trunk and update the AL1 files above. Inventory each write path by domain, caller, action, scope, safe fields, and retry key. Flag uncovered paths. Include every fleet business domain and exclude individual GPS points.
- [x] Extend `audit_events` with versioned, structured fields. Preserve existing history readers. Support nonhuman actors without fake user accounts. Index scope, organization, time, and ID.
- [x] Unit test the event shape, redaction, historical labels, and unknown actions.
- [x] Live check a migration on a populated fixture. Read the same incident and repair histories before and after. Require identical results and a clean migration rerun.
- [x] Measure p95 repair history latency with an HTTP script against 100,000 events. Fail above 120% of trunk.

## AL2. Record changes at commit

- [x] After AL1, update the AL2 files in the inventory. Replace duplicate writers. Commit each business change and its event together. Propagate the operation ID to related changes.
- [x] Unit test rollback, partial batch success, retries, no-op saves, and a change to a sensitive field. Check each inventoried action against its expected event.
- [x] Live check a platform role change, a fleet repair, a replayed mobile sync, and a supported integration write. Use a test adapter if the integration only supports reads. Compare stored events to committed changes. Force an audit insert failure and verify rollback.
- [x] Measure p95 work-order update time with the HTTP script. Fail above 120% of trunk.
- [x] Suspend and reactivate one fleet. Verify each transition writes a platform event and a separate minimal fleet event atomically.

## AL3. Authorize every history request

- [x] After AL2, register the AL3 routes and regenerate API types. Use the same access rules for list, detail, filters, and related events.
- [x] Unit test stale memberships, wrong audiences, forged organization IDs, same-time pagination, and hidden fields.
- [x] Live check both fleets and Admin with direct HTTP requests. Require zero foreign rows, counts, labels, or related IDs. An inaccessible event must look like a missing event. Inspect the fleet status response for staff IDs, reasons, and links back to Admin. Require all to be absent.
- [x] Verify a legacy event with a known organization and missing role shows **Not recorded** for the role. Exclude a fixture with ambiguous ownership from the new feeds.
- [x] Time filtered first and deep pages plus detail with the HTTP script on the AL1 fixture. Baseline repair history. Fail any p95 above 500 ms.

## AL4. Investigate platform activity

- [x] After AL3, add Admin navigation, the page, and a shared accessible sheet in the AL4 files.
- [x] Unit test filters, stale responses, focus return, unavailable fields, and refresh failure.
- [x] Live check a role change in another browser session. Confirm the list stays still until **Refresh**. Open the row, inspect the old and new roles, and dismiss with Escape. Verify no fleet activity appears.
- [x] Measure click-to-visible detail with browser timings. Baseline subscription history. Fail p95 above one second.
- [x] Obtain product review of the Admin interaction.

## AL5. Investigate fleet activity

- [x] After AL4, update the AL5 files. Add navigation under Data, localized labels, and the [required page guide](fleet-portal-user-guides.md).
- [x] Unit test role restrictions, vehicle search, related changes, and narrow layouts.
- [x] Live check a mobile change and a linked portal follow-up. Confirm the fleet admin can trace both. Switch to a manager and verify denial by URL and API. Transfer the vehicle and verify the receiving fleet sees no prior history.
- [x] Measure click-to-visible detail with browser timings. Baseline work-order history. Fail p95 above one second.
- [x] Obtain product review of the Fleet interaction.

Release only after the coverage inventory and visibility rules are accepted. Disable the new pages and read routes first if a rollback is needed. Preserve captured events and existing history screens.
