# Fresh database cutover · 14 December 2026

This release starts a new database lineage across all environments. Use a new empty application schema. The runner rejects an untracked schema containing application tables. It has no automatic drop or upgrade path for the previous lineage.

## Release order

1. Provision an empty PostgreSQL database and confirm the target instance, database and schema. Use the migration role for setup. Keep the previous API and old clients away from the new database during cutover.
2. From `backend/`, build the release and run `npm run db:migrate:compiled` with the migration connection in `DATABASE_URL`. For local TypeScript development use `npm run db:migrate`. Apply the [runtime grants](../infra/sql/app-role.sql) with the migration administrator. The runtime role has no write access to the ledger.
3. Check `SELECT version, name, applied_at FROM schema_migrations ORDER BY version`. For Stage 2 expect version 0, `0000_baseline.sql`, followed by version 1, `0001_unified_work_order_intake.sql`. Verify four plans, 17 global maintenance catalog entries and one currency control row before provisioning accounts. A second migration run should change nothing. The API bootstraps the configured admin separately. No user accounts or demonstration organizations are seeded by the baseline.
4. Run the API and scheduled jobs with the runtime connection. Keep `DB_MIGRATE_ON_START=off` in production. Follow the [deployment checks](azure-deploy.md). Verify signup, Fleet access and inspection submission on the new instance.
5. Release the matching mobile build. **First launch permanently removes previous local data, including unsynced records.** Verify an upgrade and a fresh install on each supported device platform. Sign in again, save an offline change, restart and confirm the new change is retained and syncs.

The prior backend cannot safely be pointed at this database. For a failed cutover, isolate the new instance and use a matching application and database pair. A mobile reset cannot be undone by reverting the app.

## Adding migrations

The [runner](../backend/src/db/migrate.ts) discovers sequential files in [migrations](../backend/drizzle/migrations). The next file is `0002_description.sql`. For one-time reference data add a file with the same name in [seeds](../backend/drizzle/seeds). Keep development fixtures separate. Both files contribute to a single SHA-256 checksum. Never edit or renumber an applied version.

All pending SQL and ledger writes execute in one transaction on a dedicated connection under a PostgreSQL advisory lock. Use transaction-compatible statements and omit transaction control commands in migration files. When a change needs a commit boundary, release the dependent work separately. Test both a fresh schema and an existing tracked schema. Missing, renamed, duplicate, out-of-order or modified versions fail validation.

The mobile app creates the current Drift schema at version 36. The cutover marker in application support is independent of login, logout and schema version. Preserve it in future releases. Use incremental Drift upgrades for subsequent changes. Deleting the marker repeats the wipe.

## Verification before removing the old chain

The local recovery tag `pre-baseline-stage-1` contains the original 63 SQL files and Stage 1 database changes. Verification used disposable local PostgreSQL 16.15 databases with no production data.

| Comparison | Result |
| --- | --- |
| PostgreSQL schema | Identical application DDL for 85 tables, 31 enums, 19 functions, 46 triggers, 86 explicit indexes, constraints and sequences |
| Initial rows | Identical reference values after normalizing creation timestamps |
| Shared tests | 187 passed on each runner with identical test names and outcomes. The separate real PostgreSQL concurrency test passed on both. |
| Migration safety | Two simultaneous initializers recorded one baseline. Tests cover checksum mismatch, rollback, repeated startup and refusal of untracked data. A disposable version 0001 and its seed applied once on two compiled CLI runs. Changing the seed then failed checksum verification. |
| Runtime grants | The application could insert inspections and could not update the ledger before or after reapplying the grants. |
| Mobile | Ordered SQLite catalog definitions matched the original fresh schema for personal and organization stores. Tests exercise interruption, old queues, sidecar cleanup and preservation on second launch. |

To reproduce, initialize separate empty databases using the tagged and current source. Compare schema dumps from the same PostgreSQL tools using `pg_dump -s -O -T '*_migrations'` before granting runtime privileges. Remove the random psql restrict and unrestrict lines. Compare `pg_dump -a --column-inserts -T '*_migrations'` with the same normalization and ignore generated timestamps. The excluded tables are six obsolete one-off migration markers and the replacement ledger. Currency and ownership review tables remain part of the application schema.

The shared suite excludes migration-only fixtures. Four original currency upgrade tests failed on the legacy runner because their partial setup omitted a function used by a later trigger. The comparison ran the same current currency, subscription, maintenance and ownership behaviors on both complete schemas. Historical conversion and data cleanup tests no longer run against fresh installations.

## Final checks after retirement

The backend build and 190 tests passed. The opt-in PostgreSQL concurrency test also passed separately. Mobile analysis of the changed files passed. Regenerating the Drift database in a temporary checkout gave byte-identical output. The full mobile suite passed 651 tests and reported the same 11 failures as the pre-reset copy in sign-out confirmation, units and formats, fuel entry and dashboard quick actions. Three conversion tests were retired and two reset tests added. Physical device upgrade checks remain outstanding.
