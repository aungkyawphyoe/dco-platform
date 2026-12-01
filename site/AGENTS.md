# Public site

## Run and verify

- From `site/`, run `npm ci`, `npm run dev`, `npm run lint`, and `npm run build`. Use `.env.example` for local public settings.
- For pricing changes, check `/pricing` with the public API available and with the bundled fallback. Use `npm run gen:api` if the site consumes a changed OpenAPI type.

## Work in this package

- Find pages in `src/app/` and shared localized copy in `src/content/`. Check edited routes in English and Burmese.
- Pricing loads through `src/lib/pricing.ts`. Keep the bundled `src/content/pricing-fallback.ts` aligned with the [pricing contract](../docs/pricing.md) when plan details change.
- Keep marketing layout styles in `src/app/marketing-theme.css`. Update shared tokens through the [theme generator](../docs/theme/README.md). See the [deployment guide](../docs/deployment.md) for build-time public configuration.
