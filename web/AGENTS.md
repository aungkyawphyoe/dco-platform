# Admin web

## Run and verify

- From `web/`, run `npm ci`, `npm run dev`, `npm run lint`, and `npm run build`. For local API testing, set `API_BASE_URL` to a URL ending in `/v1`.
- Run `npm run test:portal-auth` from `backend/` for login, session, or proxy changes. Run `npm run gen:api` here after changes to the web app's [OpenAPI contract](../architecture/openapi.yaml).
- Build the Docker image from the repository root so the build can read `packages/ui`. See the [deployment guide](../docs/deployment.md) for build-time configuration.

## Work in this package

- Start in `src/app/(admin)/` for staff workflows and `src/app/(owner)/` for owner-facing vehicle routes. Check `src/middleware.ts` and `src/app/api/` when a change affects access or session handling.
- Follow the [web session design](../docs/adr/web-stack.md). Keep portal credentials in server-managed HttpOnly cookies and preserve the API audience for the route.
- Use the [Admin FRD](../product/frd/admin.md) for behavior and the [shared design system](../docs/design-system.md) for UI. Regenerate shared tokens from the [theme sources](../docs/theme/README.md).

- The organization detail shows the aggregate completed trip count. Keep driver destinations, odometer readings, and route history in the Fleet Portal.

- Organization detail shows completed trip and route counts. Keep raw location data and individual trip details outside the platform Admin client.
