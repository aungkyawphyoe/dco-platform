# AutoX Platform — Deployment Guide

## Overview

Three Next.js 15 apps + one Fastify API deployed to Azure Container Apps:

| App | Container App | Domain | Port | Purpose |
|-----|---------------|--------|------|---------|
| **API** | `dco-api-24739` | api.autoxmm.com | 8080 | Fastify REST API |
| **Admin Web** | `dco-admin-web` | admin.autoxmm.com | 3000 | Admin portal (BFF, httpOnly cookies) |
| **Fleet Portal** | `dco-fleet-portal` | fleet.autoxmm.com | 3000 | Fleet management (JWT `dco-fleet`) |
| **Marketing Site** | `dco-site` | www.autoxmm.com | 3000 | Public site (no auth) |

All apps share ACR `autoxacrebd8a960`, run in `autox-prod-env`.

---

## Prerequisites

- Azure CLI (`az`) logged in, subscription `ebd8a960-72c8-4898-af1b-c9881be9a4bc`
- Resource group: `dco-rg`
- ACR: `autoxacrebd8a960`
- Container Apps env: `autox-prod-env`

---

## Per-App Details

### 1. API (Fastify) — `dco-api-24739`

Use the [production API runbook](azure-deploy.md) for every API release, including combined releases. Capture the serving revision before building. Apply [baseline migrations](azure-deploy.md#step-25--apply-migrations-out-of-band), then follow [the image-only rollout](azure-deploy.md#step-3--deploy-to-container-apps). Verify Google sign-in and signed subscription access before and after rollout.

For approved environment or secret changes, follow [the configuration procedure](azure-deploy.md#change-configuration-deliberately). Never copy a portal or website configuration onto the API.

---

### 2. Admin Web (Next.js 15) — `dco-admin-web`

**Source:** `/web`

**Build:**
```bash
# From the repository root: the Dockerfile needs packages/ui.
cd web
npm run gen:api   # regenerates src/lib/api/schema.d.ts from architecture/openapi.yaml
npm run build     # optional local verification
cd ..
az acr build --registry autoxacrebd8a960 \
  --file web/Dockerfile \
  --build-arg NEXT_PUBLIC_API_BASE_URL=https://api.autoxmm.com/v1 \
  --image dco-admin-web:v1.0.3 --image dco-admin-web:latest .
```

**Deploy:**
```bash
az containerapp update --name dco-admin-web --resource-group dco-rg --image autoxacrebd8a960.azurecr.io/dco-admin-web:v1.0.3
```

> **Important:** `NEXT_PUBLIC_*` vars are inlined into the client bundle at **build** time. The `--build-arg` above is mandatory — runtime Container App env vars alone do not reach the browser, and every client API call would silently fall back to the portal's own origin.

**Auth:** BFF via Route Handlers (`/api/auth/*`) → httpOnly cookies (`dco_admin_access`, `dco_admin_refresh`). Proxies to API with `Audience: dco-admin`.

**Env vars:**
- `NEXT_PUBLIC_API_BASE_URL=https://api.autoxmm.com/v1`
- `API_BASE_URL=https://api.autoxmm.com/v1` (server-side)

**Notes:**
- `next.config.ts` rewrites `/api/auth/*` to API
- Uses design tokens from `docs/theme/ascii-garage-{dark,light}.json` via Tailwind v4

---

### 3. Fleet Portal (Next.js 15) — `dco-fleet-portal`

**Source:** `/fleet-portal`

**Build:**
```bash
# From the repository root: the Dockerfile needs packages/ui.
cd fleet-portal
npm run gen:api
npm run build     # optional local verification
cd ..
az acr build --registry autoxacrebd8a960 \
  --file fleet-portal/Dockerfile \
  --build-arg NEXT_PUBLIC_API_BASE_URL=https://api.autoxmm.com/v1 \
  --image dco-fleet-portal:v1.1.0 --image dco-fleet-portal:latest .
```

**Deploy:**
```bash
az containerapp update --name dco-fleet-portal --resource-group dco-rg --image autoxacrebd8a960.azurecr.io/dco-fleet-portal:v1.0.2
```

> **Important:** same as Admin Web — `NEXT_PUBLIC_API_BASE_URL` must be passed via `--build-arg`; it is inlined into the browser bundle at build time, not read from Container App runtime env.

**Auth:** BFF login posts `surface: "fleet"` → API returns `dco-fleet` JWT. Cookies: `dco_fleet_access`, `dco_fleet_refresh`.

**Env vars:**
- `NEXT_PUBLIC_API_BASE_URL=https://api.autoxmm.com/v1`
- `API_BASE_URL=https://api.autoxmm.com/v1`

---

### 4. Marketing Site (Next.js 15) — `dco-site`

**Source:** `/site`

**Build:**
```bash
cd site
npm run gen:theme   # copies design tokens to Tailwind config
npm run build
az acr build --registry autoxacrebd8a960 --image dco-site:v1.0.0 --image dco-site:latest .
```

**Deploy:**
```bash
az containerapp update --name dco-site --resource-group dco-rg --image autoxacrebd8a960.azurecr.io/dco-site:v1.0.0
```

**Tag discipline:** always bump the version tag (e.g. `v1.0.0` → `v1.0.1`) on every
deploy. `az containerapp update` with the same image string as the running revision
is a no-op — even if the tag now points to a newer digest. And never deploy a tag
that was not built first: a revision referencing a missing tag goes into
`ImagePullBackOff` and the old revision keeps serving (`az containerapp replica list`
shows the reason).

**Fonts:** the site self-hosts IBM Plex (woff2 in `site/public/fonts`,
`@font-face` in `globals.css`) — do **not** switch back to `next/font/google`: the
ACR build environment cannot reach `fonts.googleapis.com` and `next build` fails.

**No auth.** Public pages: `/`, `/personal`, `/fleet`, `/pricing`, `/faq`.

**Env vars:**
- `NEXT_PUBLIC_API_BASE_URL=https://api.autoxmm.com/v1` (for pricing fetch)
- `NEXT_PUBLIC_APP_STORE_URL=https://apps.apple.com/...`
- `NEXT_PUBLIC_PLAY_STORE_URL=https://play.google.com/...`

**Pricing page:** Server-fetches `GET /v1/pricing` with fallback to `src/content/pricing-fallback.ts`.

**Design tokens:** `docs/theme/ascii-garage-{dark,light}.json` → Tailwind v4 via `gen:theme`.

---

## Custom Domains

| App | Custom Domain | Binding |
|-----|---------------|---------|
| API | api.autoxmm.com | SniEnabled, managed cert |
| Admin | admin.autoxmm.com | SniEnabled, managed cert |
| Fleet | fleet.autoxmm.com | SniEnabled, managed cert |
| Site | www.autoxmm.com | SniEnabled, managed cert |
| Site | autoxmm.com | Disabled (redirect via Cloudflare/Pages) |

Check managed certificate bindings in `autox-prod-env`.

---

## Verification Checklist

For the API, complete [all rollout checks](azure-deploy.md#step-4--wait-and-verify). These basic checks alone cannot establish success.

```bash
# API
curl -s https://api.autoxmm.com/v1/health      # {"status":"ok"}
curl -s https://api.autoxmm.com/v1/ready        # {"status":"ready"}

# Admin Web
curl -s https://admin.autoxmm.com/health        # 200 (static page)

# Fleet Portal
curl -s https://fleet.autoxmm.com/health        # 200

# Marketing Site
curl -s https://www.autoxmm.com/                # 200
```

---

## Rollback

For the API, use [single revision recovery](azure-deploy.md#rollback-to-a-previous-revision). The commands below apply only to web apps already configured for multiple revisions.

```bash
# List revisions
az containerapp revision list --name <app> --resource-group dco-rg --query "[].name" -o tsv

# Set traffic to previous revision
az containerapp ingress traffic set --name <app> --resource-group dco-rg --revision-weight <old-revision>=100
```

---

## Common Issues

| Issue | Fix |
|-------|-----|
| `ECONNREFUSED` on migrate | Use [the approved migration host and baseline credential](azure-deploy.md#step-25--apply-migrations-out-of-band) |
| 401 on new endpoint | Check `publicPaths` in `auth.ts` or `config: { public: true }` on route |
| License 500 | Restore the [existing signing key reference](azure-deploy.md#check-production-configuration-before-and-after-rollout). Never generate a new key as a repair. |
| CORS error | Review the approved origins and follow [targeted configuration updates](azure-deploy.md#change-configuration-deliberately). |
| Build fails (types) | Run `npm run gen:api` in web/fleet-portal after API OpenAPI changes |
| Deploy "did nothing" | Old content still serving: (1) the deployed tag was never built → `ImagePullBackOff`, check `az containerapp replica list`; (2) tag not bumped → update was a no-op; always use a new tag per deploy |
| Site build fails on fonts | `next/font/google` cannot reach Google Fonts from ACR — fonts are self-hosted in `site/public/fonts`; keep `@font-face` setup |

---

## Secret rotation

Treat credential rotation as a separate change. Follow [the production configuration procedure](azure-deploy.md#change-configuration-deliberately) for the API. Keep previous secret references available until rollback is no longer needed.

## CI/CD (Future)

Automate the same build, migration, revision comparison, and authenticated checks as the [manual API runbook](azure-deploy.md). Require an explicit target for each service.

### Marketing store links

Set `NEXT_PUBLIC_PLAY_STORE_URL` and, when available, `NEXT_PUBLIC_APP_STORE_URL` before building the site. Next.js embeds these public URLs at build time; changing the runtime environment alone does not update them. Container builds accept both names as `--build-arg` values. Unset stores are hidden. `.env.example` is documentation, not loaded configuration; use `.env.local` for local development.
