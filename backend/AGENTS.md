# Backend

## Run and verify

- Use Node.js 22 or later and run commands from `backend/`. Install with `npm ci`, then follow the [local setup](README.md#local) for PostgreSQL and `.env`. Start the API with `npm run dev` and check `GET /v1/health`.
- Run `npm run build` for the TypeScript build. Run `npm test` for the Vitest suite or pass a file, for example `npm test -- test/fleet.test.ts`. Integration tests use the PGlite setup in `test/helpers.ts`.
- Run `npm run test:portal-auth` when changing login, session, or proxy behavior used by either portal. Install both portals' dependencies first.

## Work in this package

- Find route registration in `src/app.ts` and handlers in `src/modules/`. Find runtime configuration in `src/config/env.ts`.
- Change `src/db/schema.ts` and add numbered SQL under `drizzle/` when updating the database. Register the SQL in `src/db/migrate.ts` and verify it can run again on an existing database.
- Update [OpenAPI](../architecture/openapi.yaml) when an HTTP contract changes. Regenerate types in affected web apps with `npm run gen:api`.
- Follow the [database boundary](../docs/security-database-boundary.md) and [deployment runbook](../docs/azure-deploy.md) for production migrations. Apply them with the migration role before rollout.

- Trip completions use the shared record transaction and sync outboxes. Keep trip changes author-scoped for mobile and enforce ownership-period access. See the [Trips design](../architecture/trips-and-routes.md).

- Keep trip amendments and dispatch events revision-bound and idempotent. Raw tracks use a separate author-only API, with 30-day retention. Never add raw points to sync payloads or portal reports.
