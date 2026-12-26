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

### 2. Admin Web — `dco-admin-web`

Build [web/Dockerfile](../web/Dockerfile) with `web/` and `packages/ui/` in the context. Staff sessions use the `dco-admin` audience. After rollout, sign in at [Admin Web](https://admin.autoxmm.com/login), check a directory and subscription history, then sign out.

### 3. Fleet Portal — `dco-fleet-portal`

Build [fleet-portal/Dockerfile](../fleet-portal/Dockerfile) with `fleet-portal/` and `packages/ui/` in the context. Keep the Dockerfile’s font loader repair and bundled Myanmar font. Fleet sessions use the `dco-fleet` audience. Sign in at [Fleet Portal](https://fleet.autoxmm.com/login) with an active organization membership. Check organization context, vehicles, role permissions and both languages, then sign out.

#### Release either portal

Deploy one portal at a time. A change to `packages/ui` can require both builds. For a portal-only change, leave the API, database and infrastructure alone.

1. Run `npm ci`, `npm run lint` and `npm run build` in the selected package. Run `npm run gen:api` before building if the OpenAPI contract changed. Run `npm run test:portal-auth` in `backend/` for authentication or proxy changes.
2. Confirm the subscription and capture the serving revision, image and traffic weights. Resolve any difference between the latest and serving revisions before inheriting the latest template.
3. From the repository root, prepare a clean context with the two directories listed above. Exclude local environment files, dependency folders and build outputs. Build for `linux/amd64` with `NEXT_PUBLIC_API_BASE_URL=https://api.autoxmm.com/v1`. The server reads `API_BASE_URL` first. Preserve its production value.
4. Use a new image tag for each build. After ACR succeeds, update only the selected app’s image using that same tag. Preserve configuration, secrets, registry access and revision mode.
5. Check the serving image, revision health, traffic and the signed-in workflows above. In single revision mode, roll back by updating to the captured image. In multiple revision mode, restore the captured traffic weights on healthy revisions.

Local step-by-step plans live in `docs/deployments/admin-web.md` and `docs/deployments/fleet-portal.md` when present. Git ignores that directory.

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
curl -sS -o /dev/null -w '%{http_code}\n' https://admin.autoxmm.com/login  # 200

# Fleet Portal
curl -sS -o /dev/null -w '%{http_code}\n' https://fleet.autoxmm.com/login  # 200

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
