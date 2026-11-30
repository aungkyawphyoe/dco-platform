# Theme sources

`ascii-garage-dark.json` and `ascii-garage-light.json` are the theme sources for Admin, Fleet, the marketing site, and Flutter.

Run `node tools/generate-theme.mjs` after editing either file. The generator writes the same `theme-tokens.css` for all three web apps and writes `dco_tokens.g.dart` for Flutter. Web corner sizes come from `web.radius`. Flutter corner sizes come from `mobile.radius`. Marketing control and layout rules live in `site/src/app/marketing-theme.css`.

Read [the implementation reference](ascii-garage-reference.md) for the mobile mapping and marketing layout rules.

Historical plans: [layout](../design-explorations/2026-11-19-marketing-layout-plan.md) and [implementation](../design-explorations/2026-11-19-marketing-implementation-plan.md).
