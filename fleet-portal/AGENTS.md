# Fleet Portal

## Run and verify

- Run `npm ci`, `npm run dev`, `npm run lint`, and `npm run build` from `fleet-portal/`. Set `API_BASE_URL` to your local API URL ending in `/v1` when testing against a local backend.
- Sign in with an active Enterprise organization member for the role under test. Run `npm run test:portal-auth` from `backend/` for auth or proxy changes.
- Run `npm run gen:api` after changes to the portal's [OpenAPI contract](../architecture/openapi.yaml). Build the Docker image from the repository root so the build can read `packages/ui`.

## Work in this package

- Start with `src/app/(fleet)/` for feature routes, `src/lib/api/hooks.ts` for fleet queries, and `src/app/api/` for server-side session and proxy handlers. Keep the Fleet session scoped to the `dco-fleet` audience.
- Follow the [Fleet product requirements](../product/frd/fleet-management.md) and [design system](../docs/design-system.md). Update shared theme sources through the [theme generator](../docs/theme/README.md).

## UI and UX design

- Keep appearance and account controls in the top bar. Use plain sidebar section headings and give each destination an icon and label.
- Use tabs when a screen has two distinct lists. Put configuration or details in the first tab and history in the second. Open the first tab by default.
- On pages that display records, open create and edit forms in a dialog using the shared `Modal` component. Keep the main page for the records and the actions that open those dialogs.
- When a list has no records, show an empty-state card using the shared `EmptyState` component. Follow the [Workshops page](<src/app/(fleet)/workshops/page.tsx>) for layout and use copy that tells users what they can do next.

## User Guides

Every new user-facing Fleet Portal feature must include an in-page User Guide at its primary feature heading. Add the guide in the same change as the feature. Update existing guides when workflows, labels, or role permissions change.

Use the shared guide components and follow the acceptance checks in [Fleet Portal User Guides](../docs/fleet-portal-user-guides.md).

- **Operation → Trips** uses accepted odometer submissions. Keep the ledger restricted to Fleet Admins and Managers and update the Trip Guide when filters or review behavior change.

- **Operation → Routes** manages templates, assignments, route progress, and variance alerts. Distinguish recorded spend, estimated operating cost, and missing coverage in the ledger and User Guide.
