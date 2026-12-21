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

For a new instance follow the [fresh database cutover](database-baseline.md). Build the matching backend first. The runner validates the ledger and applies pending migrations and seeds once. Run it from a machine the PostgreSQL firewall permits, or from a Container Apps job inside Azure.

Migrations run as `dcoadmin`, so new tables stay reachable by the runtime role: `infra/sql/app-role.sql` sets `ALTER DEFAULT PRIVILEGES FOR ROLE dcoadmin`, and re-running it is safe.

---

## Step 3 — Deploy to Container Apps

Routine API releases update the image on the existing production Container App. Start from the serving revision and keep its environment variables and the app-level secrets. You only need to set environment variables when intentionally changing configuration.

Before using the CLI, confirm the latest revision is the ready, serving revision. If the latest revision failed or differs from the serving revision, use the serving revision as the source in the portal.

```bash
az containerapp update \
  --name dco-api-24739 \
  --resource-group dco-rg \
  --image 'dcoacr24739.azurecr.io/dco-api:<tag>'
```

In the Azure portal, open `dco-api-24739` in `dco-rg` and go to **Revisions and replicas**. Use the serving revision as the source for a new revision. In the container editor, change the image to the new tag or digest. Give the revision a unique suffix. Review the inherited environment variables and secret references before creating the revision. [Manage Azure Container Apps revisions](https://learn.microsoft.com/azure/container-apps/revisions-manage)

If you deploy through ARM, preserve the serving revision's container definitions when updating the image. Container and environment arrays in a merge patch are replaced in full. For an image-only deployment, omit `properties.configuration` so app-level settings such as secrets and ingress stay in place. [Container Apps update API](https://learn.microsoft.com/en-us/rest/api/resource-manager/containerapps/container-apps/update)

Use `--set-env-vars` when deliberately adding or updating individual settings. The previous full-array deployment recipe omitted Google OAuth and license signing. Azure revision history shows the license signing variable was present on `v170` and absent on the December 4, 2026 revisions `v1739`, `v1740`, and `v1740a`. An API without signing can save a Standard term in Admin while mobile continues applying Free limits.

The repository's [Bicep template](../infra/app.bicep) is a provisioning template. It omits the production Google and license settings and uses a placeholder API URL. Before using infrastructure-as-code to manage the live app, account for its full production configuration, including secret references and the restricted database credential.

### Check production configuration before and after rollout

Run this read-only check before changing the image and again when the new revision is ready. It prints revision and traffic metadata, selected public settings, and secret names and references.

```bash
az containerapp show --name dco-api-24739 --resource-group dco-rg \
  --query '{
    latest:properties.latestRevisionName,
    ready:properties.latestReadyRevisionName,
    traffic:properties.configuration.ingress.traffic,
    publicSettings:properties.template.containers[].env[] | [?contains(`["APP_ENV","PUBLIC_API_URL","LICENSE_KID","DB_MIGRATE_ON_START","CORS_ORIGINS","PLAY_BILLING_ENABLED","PLAY_PACKAGE_NAME","PLAY_RTDN_AUDIENCE","PLAY_RTDN_SERVICE_ACCOUNT"]`,name)].{name:name,value:value},
    googleClientIdPresent:contains(properties.template.containers[].env[].name,`"GOOGLE_CLIENT_ID"`),
    secretRefs:properties.template.containers[].env[] | [?secretRef].{name:name,ref:secretRef},
    secretNames:properties.configuration.secrets[].name
  }' --output json
```

| Check | Expected production configuration |
|---|---|
| Google sign-in | `GOOGLE_CLIENT_ID` is configured, `GOOGLE_CLIENT_SECRET` references `google-client-secret`, and `PUBLIC_API_URL=https://api.autoxmm.com/v1`. |
| Subscription access | `LICENSE_KID` matches a public key shipped in [the mobile keyring](../mobile/assets/license_keys.json). The current production key ID is `lic-2026-10-23`. `LICENSE_ED25519_KEY` references `license-ed25519-key`. |
| Android billing | Preserve the [Play settings](google-play-subscriptions.md), including the sales switch. `PLAY_SERVICE_ACCOUNT_JSON` references `play-service-account-json`. Verify the package and authenticated push audience against production. |
| Runtime | `APP_ENV=prod`, `DB_MIGRATE_ON_START=off`, and `DATABASE_URL` references `database-url-app-baseline` for `dco_baseline`. Keep existing JWT and media signing secret references and CORS origins. |

Confirm the referenced secrets exist. If any check fails, resolve the configuration before proceeding. For license restoration, use the existing private key that matches the mobile public key and store it in the app-level secret or a Key Vault-backed secret reference. Keep historical secrets needed by rollback revisions. [Restore missing Google settings](auth-provider-setup.md#restore-google-sign-in-in-production)

The backend startup check for `dco-api-24739` covers Google settings and the callback base URL. License signing is checked separately. After rollout, verify Google sign-in and refresh **Plans & subscriptions** on a known paid test account. Confirm the current plan and Garage limits both reflect the paid plan. If using an authenticated API smoke check, verify `GET /v1/me/license` returns a license that the mobile keyring accepts. Keep the response token out of logs. A healthy process or a visible subscription term alone does not prove license issuance works. [Azure revision traffic behavior](https://learn.microsoft.com/azure/container-apps/revisions)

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

Keep applied migrations immutable. Retire columns in a new version. Existing dropped slots remain allocated.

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

### Check Google sign-in start

Run one request after the new revision receives production traffic. The check prints a boolean and exits nonzero for an HTTP error or an unexpected callback. It keeps the flow ID, exchange secret, and full authorization URL out of the output.

```bash
set -o pipefail
curl --fail --silent --show-error --max-time 15 \
  --header 'Content-Type: application/json' --data '{}' \
  https://api.autoxmm.com/v1/auth/social/google/start |
  jq -e '(.authorization_url // "") as $url
    | ($url | startswith("https://accounts.google.com/"))
      and ($url | test("[?&]redirect_uri=https%3A%2F%2Fapi\\.autoxmm\\.com%2Fv1%2Fauth%2Fsocial%2Fgoogle%2Fcallback(&|$)"))
      and ($url | test("[?&]code_challenge_method=S256(&|$)"))'
```

After restoring Google credentials, complete **Continue with Google** on a device to verify the token exchange and app session.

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

Compare the environment variable names and secret references with the serving or last known-good revision. Inspect the startup logs for missing settings or unresolved secret references.

```bash
az containerapp show --name dco-api-24739 --resource-group dco-rg \
  --query 'properties.template.containers[].env[].{name:name,secretRef:secretRef}' -o table
```

### Health probe failing

If the container runs but never passes readiness, check:
1. Database connection: with `DB_MIGRATE_ON_START=off` the API does not issue DDL at startup. If the DB is down or unreachable, startup still hangs. Schema drift shows up as a runtime query error, not a boot failure — apply migrations first (Step 2.5).
2. Memory: the container has 1Gi. If the process exceeds this, it gets OOM-killed.
3. Probe timing: readiness fires after 10s. If startup takes longer, increase `initialDelaySeconds`.

### Rollback to a previous revision

Follow [Step 3](#step-3--deploy-to-container-apps) with the previous known-good image and a new revision suffix. Use the current environment settings and secret references.

---

## Secrets Reference

The production API uses these Container App secrets.

| Secret | Value |
|--------|-------|
| `database-url` | `postgres://dcoadmin:<PG_PASSWORD>@dco-pg-24739.postgres.database.azure.com:5432/dco?sslmode=require` — **migrations only** |
| `database-url-app` | `postgres://dco_app:<APP_PASSWORD>@dco-pg-24739.postgres.database.azure.com:5432/dco?sslmode=require` — API runtime, DML only |
| `jwt-access-secret` | 64-char hex |
| `jwt-refresh-secret` | 64-char hex |
| `media-signing-key` | Min 8 chars (can match access secret) |
| `google-client-secret` | Secret for the production Google web OAuth client |

---

## Trip Log and Fleet Routes rollout

Trip execution is included in the baseline. Apply pending migrations with the migration role before releasing the new portals or mobile app. Release the API before the Driver client so route assignments and events use the new endpoints.

For the optional GPS pilot, configure `TRIP_GPS_ENABLED=on` on the API and build the mobile release with `--dart-define=DCO_TRIP_GPS=true`. The driver opts in per trip. Android and iOS need location permission on the device. Verify start and finish in airplane mode, a screen lock, denied or revoked permission, interruption and resume, batch upload after reconnect, and removal of a track. Use a test trip and test fleet before broader rollout.
