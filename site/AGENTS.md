# Public site

## Run and verify

- From `site/`, run `npm ci`, `npm run dev`, `npm run lint`, and `npm run build`. Use `.env.example` for local public settings.
- For pricing changes, check `/pricing` with the public API available and with the bundled fallback. Use `npm run gen:api` if the site consumes a changed OpenAPI type.

## Work in this package

- Find pages in `src/app/` and shared localized copy in `src/content/`. Check edited routes in English and Burmese.
- Pricing loads through `src/lib/pricing.ts`. Keep the bundled `src/content/pricing-fallback.ts` aligned with the [pricing contract](../docs/pricing.md) when plan details change.
- Keep marketing layout styles in `src/app/marketing-theme.css`. Update shared tokens through the [theme generator](../docs/theme/README.md). See the [deployment guide](../docs/deployment.md) for build-time public configuration.

## Public user guides

- Edit tutorials in `src/content/docs/`. Keep each guide's English and Burmese articles paired by slug and in the same order. The catalog uses that order for the sidebar and Previous and Next links.
- When changing a tutorial, set its `updatedOn` field to the revision date in `YYYY-MM-DD` format.
- Put new tutorial screenshots in `public/docs/` and provide localized captions. Use demo data or remove personal and vehicle identifiers before adding screenshots.
- Generate client Word manuals from the site catalog. Follow the [export and Drive publishing instructions](../user-manual/README.md).

- Trip and route guides must distinguish manual logging, opt-in GPS, and dispatched fleet routes. Explain coverage limits for estimated costs. Keep English and Burmese article slugs paired.
