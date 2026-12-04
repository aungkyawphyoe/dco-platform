# Azure Manual Deployment Guide

Step-by-step guide for deploying the AutoX backend API to Azure Container Apps. Use this when `azd deploy` is unavailable or when you need fine-grained control over the deployment.

> **Operational change: migrations are not applied at startup.**
>
> Every backend deploy must apply migrations first, with the administrator credential (`database-url`), before deploying the image. The API runs as `dco_app`, which has DML rights only (`DB_MIGRATE_ON_START=off`). A build that expects new schema without a prior migration fails at query time, not at boot — the revision still reports healthy. See [Step 2.5](#step-25--apply-migrations-out-of-band) and the [database boundary](security-database-boundary.md).

```bash
cd backend
ADMIN_DATABASE_URL=$(az containerapp secret show --name dco-api-24739 --resource-group dco-rg \
  --secret-name database-url --query value -o tsv)
DATABASE_URL="$ADMIN_DATABASE_URL" npm run db:migrate:compiled
```

---

## Prerequisites

- Azure CLI logged in (`az login`)
- Subscription set (`az account set --subscription <id>`)
- Docker running locally (for local builds) or use ACR Tasks (cloud builds)
- Access to the `dco-rg` resource group

---

## Resource Map

| Resource | Name | Purpose |
|----------|------|---------|
| Resource Group | `dco-rg` | All resources live here |
| Container App | `dco-api-24739` | The running API |
| Container Registry | `dcoacr24739` | Docker image storage |
| PostgreSQL | `dco-pg-24739` | Database |
| Managed Environment | `dco-env-24739` | Container Apps environment |
| Log Analytics | `log-24739` | Logs and diagnostics |
| App Insights | `appi-24739` | Telemetry |

**Production URL:** `https://api.autoxmm.com/v1` (custom domain; CNAME → `dco-api-24739.wonderfulplant-4ba5225f.southeastasia.azurecontainerapps.io`)

---

## Step 1 — Build the Docker Image

### Option A: Local build (Docker Desktop running)

```bash
cd backend/
docker build -t dcoacr24739.azurecr.io/dco-api:<tag> .
docker push dcoacr24739.azurecr.io/dco-api:<tag>
```

### Option B: ACR Task (no Docker needed)

```bash
az acr build \
  --registry dcoacr24739 \
  --image dco-api:<tag> \
  --image dco-api:latest \
  --file backend/Dockerfile \
  backend/
```

ACR Tasks build in the cloud and push directly. Takes ~90 seconds.

**Tag convention:** `v1.3.5`, `v1.4.0`, etc. Always rebuild if the previous image can't be pulled (corrupted layers happen).

---

## Step 2 — Verify Image Exists in ACR

```bash
az acr repository show-manifests \
  --name dcoacr24739 \
  --repository dco-api \
  --query "[?contains(tags, '<tag>')].{digest:digest, tags:tags, timestamp:timestamp}" \
  --output table
```

Confirm the digest is present and the timestamp is recent.

---

## Step 2.5 — Apply migrations (out of band)

Production runs the API with `DB_MIGRATE_ON_START=off`, so the API process never issues DDL. Apply schema changes before deploying the image that needs them, using the administrator credential (`database-url`), never the runtime credential (`database-url-app`).

```bash
cd backend
# ADMIN_DATABASE_URL is the `database-url` secret value.
ADMIN_DATABASE_URL=$(az containerapp secret show --name dco-api-24739 --resource-group dco-rg \
  --secret-name database-url --query value -o tsv)
DATABASE_URL="$ADMIN_DATABASE_URL" npm run db:migrate:compiled
```

The runner replays every file in `drizzle/` and is replay-safe. Run it from a machine the PostgreSQL firewall permits, or from a Container Apps job inside Azure.

Migrations run as `dcoadmin`, so new tables stay reachable by the runtime role: `infra/sql/app-role.sql` sets `ALTER DEFAULT PRIVILEGES FOR ROLE dcoadmin`, and re-running it is safe.

---

## Step 3 — Deploy to Container Apps

Use the **REST API PATCH** method. This is the only reliable way to update secrets + env vars + image in a single operation. The `az containerapp update` and `az containerapp ingress traffic set` CLIs strip secrets.

```bash
RESOURCE_ID="/subscriptions/58ba6f9b-1144-44cb-92c7-18e4bda5a6e2/resourceGroups/dco-rg/providers/Microsoft.App/containerapps/dco-api-24739"
ACCESS_TOKEN=$(az account get-access-token --query accessToken -o tsv)

curl -s -X PATCH "https://management.azure.com${RESOURCE_ID}?api-version=2024-03-01" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "properties": {
      "configuration": {
        "ingress": {
          "external": true,
          "targetPort": 8080,
          "transport": "auto",
          "allowInsecure": false
        },
        "secrets": [
          {"name": "database-url", "value": "<ADMIN_DATABASE_URL>"},
          {"name": "database-url-app", "value": "<RUNTIME_DATABASE_URL>"},
          {"name": "jwt-access-secret", "value": "<JWT_ACCESS_SECRET>"},
          {"name": "jwt-refresh-secret", "value": "<JWT_REFRESH_SECRET>"},
          {"name": "media-signing-key", "value": "<MEDIA_SIGNING_KEY>"}
        ]
      },
      "template": {
        "revisionSuffix": "<REVISION_SUFFIX>",
        "containers": [
          {
            "name": "dco-api-24739",
            "image": "dcoacr24739.azurecr.io/dco-api:<TAG>",
            "resources": {"cpu": 0.5, "memory": "1Gi"},
            "probes": [
              {"httpGet": {"path": "/v1/health", "port": 8080}, "initialDelaySeconds": 15, "periodSeconds": 30, "type": "Liveness"},
              {"httpGet": {"path": "/v1/ready", "port": 8080}, "initialDelaySeconds": 10, "periodSeconds": 10, "type": "Readiness"}
            ],
            "env": [
              {"name": "APP_ENV", "value": "prod"},
              {"name": "PORT", "value": "8080"},
              {"name": "JWT_OWNER_AUD", "value": "dco-owner"},
              {"name": "JWT_FLEET_AUD", "value": "dco-fleet"},
              {"name": "JWT_WORKSHOP_AUD", "value": "dco-workshop"},
              {"name": "JWT_ADMIN_AUD", "value": "dco-admin"},
              {"name": "JWT_ACCESS_TTL", "value": "15m"},
              {"name": "JWT_REFRESH_TTL", "value": "2160h"},
              {"name": "MAIL_PROVIDER", "value": "stdout"},
              {"name": "MAIL_FROM", "value": "noreply@localhost"},
              {"name": "MEDIA_DRIVER", "value": "local"},
              {"name": "DATABASE_URL", "secretRef": "database-url-app"},
              {"name": "DB_MIGRATE_ON_START", "value": "off"},
              {"name": "JWT_ACCESS_SECRET", "secretRef": "jwt-access-secret"},
              {"name": "JWT_REFRESH_SECRET", "secretRef": "jwt-refresh-secret"},
              {"name": "MEDIA_SIGNING_KEY", "secretRef": "media-signing-key"},
              {"name": "BOOTSTRAP_ADMIN_EMAIL", "value": "<ADMIN_EMAIL>"},
              {"name": "BOOTSTRAP_ADMIN_PASSWORD", "value": "<ADMIN_PASSWORD>"},
              {"name": "PUBLIC_API_URL", "value": "https://api.autoxmm.com/v1"},
              {"name": "DEPLOY_TS", "value": "<TIMESTAMP>"}
            ]
          }
        ],
        "scale": {"minReplicas": 1, "maxReplicas": 3}
      }
    }
  }' | jq '.properties.provisioningState // "submitted"'
```

**Replace these placeholders:**
- `<TAG>` — Docker image tag (e.g. `v1.4.0`)
- `<REVISION_SUFFIX>` — Unique revision name (e.g. `v143`). Increment from the latest.
- `<ADMIN_DATABASE_URL>` — Full Postgres connection string for `dcoadmin` with `?sslmode=require` (migrations only)
- `<RUNTIME_DATABASE_URL>` — Full Postgres connection string for `dco_app` with `?sslmode=require` (API runtime)
- `<JWT_ACCESS_SECRET>` — 64-char hex string
- `<JWT_REFRESH_SECRET>` — 64-char hex string
- `<MEDIA_SIGNING_KEY>` — Min 8 chars (can reuse access secret)
- `<ADMIN_EMAIL>` — Bootstrap admin email
- `<ADMIN_PASSWORD>` — Bootstrap admin password
- `<TIMESTAMP>` — e.g. `20260916120000`

The PATCH returns HTTP 202 (accepted). The deployment runs asynchronously.

---

## Step 4 — Wait and Verify

### Check database migration headroom

Deploy schema changes through the repository SQL migrations. Avoid schema push against production. PostgreSQL retains attribute slots for dropped columns, so repeated add and drop cycles can exhaust the table limit even when few columns are visible.

Use this read-only query before a schema change if a table has a history of repeated DDL:

```sql
SELECT n.nspname AS schema_name, c.relname AS table_name,
       MAX(a.attnum) AS highest_attribute_slot,
       COUNT(*) FILTER (WHERE a.attisdropped) AS dropped_slots,
       COUNT(*) FILTER (WHERE NOT a.attisdropped) AS live_columns
FROM pg_attribute a
JOIN pg_class c ON c.oid = a.attrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p') AND a.attnum > 0
GROUP BY n.nspname, c.relname
ORDER BY highest_attribute_slot DESC;
```

The startup runner replays migration files. When a migration retires a column, guard the earlier creation step so replay cannot recreate it on subsequent boots. This prevents future slot consumption. Existing dropped slots remain allocated.

### Check revision status

```bash
az containerapp revision list \
  --name dco-api-24739 \
  --resource-group dco-rg \
  --query "[].{name:name, runningState:properties.runningState, image:properties.template.containers[0].image}" \
  --output table
```

Wait for the **intended revision and image** to reach `Running` and confirm that revision is serving traffic. A healthy public endpoint can still be served by a previous revision while the latest one fails startup.

### Check health endpoints

```bash
curl -s https://api.autoxmm.com/v1/health | jq .
curl -s https://api.autoxmm.com/v1/ready | jq .
```

Expected: `{"status": "ok"}` and `{"status": "ready"}`.

### Check startup logs

```bash
WORKSPACE_ID=$(az containerapp env show \
  --ids "/subscriptions/58ba6f9b-1144-44cb-92c7-18e4bda5a6e2/resourceGroups/dco-rg/providers/Microsoft.App/managedEnvironments/dco-env-24739" \
  --query "properties.appLogsConfiguration.logAnalyticsConfiguration.customerId" -o tsv)

az monitor log-analytics query -w "$WORKSPACE_ID" \
  --analytics-query "ContainerAppConsoleLogs_CL | where ContainerAppName_s == 'dco-api-24739' | order by TimeGenerated desc | take 20" \
  --output table
```

You should see `[STARTUP]` messages and `Server listening at` in the logs.

### Verify the runtime database role

The API must connect as `dco_app` (DML only), never as `dcoadmin`. Confirm from the server side after a request has been served:

```bash
# ADMIN_DATABASE_URL is the `database-url` secret value.
psql "$ADMIN_DATABASE_URL" -c "SELECT usename, count(*) FROM pg_stat_activity GROUP BY 1 ORDER BY 1;"
```

`dco_app` should own the API's connections. Then confirm the boundary holds:

```bash
psql "$RUNTIME_DATABASE_URL" -c "SELECT count(*) AS tables_missing_dml FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relkind='r' AND NOT (has_table_privilege('dco_app', c.oid, 'SELECT') AND has_table_privilege('dco_app', c.oid, 'INSERT') AND has_table_privilege('dco_app', c.oid, 'UPDATE') AND has_table_privilege('dco_app', c.oid, 'DELETE'));"
psql "$RUNTIME_DATABASE_URL" -c "ALTER TABLE users ADD COLUMN should_fail integer;"   # expect: must be owner of table users
```

---

## Step 5 — Verify the New Endpoint

```bash
# Should return 401 (not 404) — proves the route is registered
curl -s https://api.autoxmm.com/v1/me/entitlements | jq .
```

---

## Troubleshooting

### Revision stuck in "Activating"

Check system logs — this usually means the image can't be pulled:

```bash
az monitor log-analytics query -w "$WORKSPACE_ID" \
  --analytics-query "ContainerAppSystemLogs_CL | where ContainerAppName_s == 'dco-api-24739' | order by TimeGenerated desc | take 20" \
  --output table
```

**Common causes:**
- `ImagePullFailure` — The image tag exists but layers are corrupted. Rebuild with `az acr build`.
- `ImagePullFailure` with `unauthorized` — Managed identity lost ACR pull role. Reassign:
  ```bash
  PRINCIPAL_ID=$(az containerapp show --name dco-api-24739 --resource-group dco-rg --query "identity.principalId" -o tsv)
  az role assignment create \
    --assignee "$PRINCIPAL_ID" \
    --role AcrPull \
    --scope "/subscriptions/58ba6f9b-1144-44cb-92c7-18e4bda5a6e2/resourceGroups/dco-rg/providers/Microsoft.ContainerRegistry/registries/dcoacr24739"
  ```

### Container starts but Node.js crashes immediately (zero logs)

Almost always means **env vars are missing**. The `az containerapp update` CLI strips env vars and secrets silently. Always use the REST API PATCH method (Step 3) which preserves them.

Verify env vars are set:
```bash
az containerapp show --name dco-api-24739 --resource-group dco-rg \
  --query "properties.template.containers[0].env | length(@)" -o tsv
```

Should be 17. If 0, the secrets/envs were stripped — redeploy with PATCH.

### Health probe failing

If the container runs but never passes readiness, check:
1. Database connection: with `DB_MIGRATE_ON_START=off` the API does not issue DDL at startup. If the DB is down or unreachable, startup still hangs. Schema drift shows up as a runtime query error, not a boot failure — apply migrations first (Step 2.5).
2. Memory: the container has 1Gi. If the process exceeds this, it gets OOM-killed.
3. Probe timing: readiness fires after 10s. If startup takes longer, increase `initialDelaySeconds`.

### Rollback to a previous revision

There's no direct rollback command in single-revision mode. Deploy the previous image tag as a new revision:

```bash
# Redeploy v1.2 (or any known-good tag) using the same PATCH command from Step 3
# Change the image tag and increment revisionSuffix
```

---

## Secrets Reference

These are the current production secret values. **Rotate if exposed.**

| Secret | Value |
|--------|-------|
| `database-url` | `postgres://dcoadmin:<PG_PASSWORD>@dco-pg-24739.postgres.database.azure.com:5432/dco?sslmode=require` — **migrations only** |
| `database-url-app` | `postgres://dco_app:<APP_PASSWORD>@dco-pg-24739.postgres.database.azure.com:5432/dco?sslmode=require` — API runtime, DML only |
| `jwt-access-secret` | 64-char hex |
| `jwt-refresh-secret` | 64-char hex |
| `media-signing-key` | Min 8 chars (can match access secret) |

---

## What NOT to Do

1. **Do not use `az containerapp update`** — It strips secrets and env vars, causing silent crashes.
2. **Do not use `az containerapp ingress traffic set`** — Fails in single-revision mode and doesn't help.
3. **Do not use REST API PUT** — Also strips secrets. Only PATCH works correctly.
4. **Do not skip the `revisionSuffix`** — Without it, you may not get a new revision.
5. **Do not forget the `DEPLOY_TS` env var** — It forces a new revision even if nothing else changed.
6. **Do not deploy backend changes without running migrations first** — The API no longer migrates at startup. Apply migrations with the `database-url` (administrator) credential, then deploy the image. Skipping this leaves the revision healthy while queries fail at runtime.

## Trip Log and Fleet Routes rollout

Apply backend migration `0054_trip_execution.sql` with the migration role before releasing the new portals or mobile app. Migration 0054 is additive. Release the API before the Driver client so route assignments and events use the new endpoints.

For the optional GPS pilot, configure `TRIP_GPS_ENABLED=on` on the API and build the mobile release with `--dart-define=DCO_TRIP_GPS=true`. The driver opts in per trip. Android and iOS need location permission on the device. Verify start and finish in airplane mode, a screen lock, denied or revoked permission, interruption and resume, batch upload after reconnect, and removal of a track. Use a test trip and test fleet before broader rollout.
