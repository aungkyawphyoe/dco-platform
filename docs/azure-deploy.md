# Deploy the AutoX API to Azure Container Apps

Use this runbook for every production backend release, including releases with the web apps. Start in the repository root. Run the Bash blocks in order in one terminal. Stop on any failed command.

> **For operators and AI agents**
>
> For a routine release, change only the image of the existing Container App. Preserve every environment setting, secret reference, app secret, registry, identity, ingress rule, and scale setting. Never reconstruct the environment from this page. Never run `azd up`, provision infrastructure, or apply [the provisioning template](../infra/app.bicep) as a release step. A previous environment replacement disabled Google sign-in and license signing while health checks still passed.

## Prerequisites

Use Azure CLI with Container Apps support, Node.js 22 or later, npm, Bash, curl, and jq. Use a trusted terminal with shell tracing off. Never print connection strings, tokens, secret values, complete app JSON, or raw logs. Do not use `--debug`. Use an approved migration host with database access. Keep the production firewall closed.

| Resource | Production target |
|---|---|
| Subscription | `ebd8a960-72c8-4898-af1b-c9881be9a4bc` |
| Resource group and app | `dco-rg` and `dco-api-24739` |
| Container Apps environment | `autox-prod-env` |
| Registry and repository | `autoxacrebd8a960.azurecr.io/dco-api` |
| PostgreSQL server and database | `autox-pg-hk-ebd8a960.postgres.database.azure.com` and `dco_baseline` |
| API | `https://api.autoxmm.com/v1` |

## Capture the serving revision

Sign in with `az login` if necessary. Start a fresh Bash session. Keep the baseline file until verification or rollback finishes.

```bash
set +x
set -eo pipefail
az account set --subscription ebd8a960-72c8-4898-af1b-c9881be9a4bc
BASELINE=$(mktemp)
printf 'Keep this baseline path for recovery: %s\n' "$BASELINE"
node docs/check-api-release.mjs > "$BASELINE"
SOURCE=$(jq -er .revision "$BASELINE")
OLD_IMAGE=$(jq -er .image "$BASELINE")
printf 'Serving revision %s\nRollback image %s\n' "$SOURCE" "$OLD_IMAGE"
```

The [read-only checker](check-api-release.mjs) queries the revision that receives traffic. It requires one healthy, running revision with 100% traffic in single revision mode. The latest and ready revisions must match that revision. The file contains release metadata and secret names. The checker never calls the secret value API. It compares revision settings in memory and omits their values from the snapshot.

If the checker stops, [inspect the serving revision](#inspect-the-serving-revision). Resolve the discrepancy before a routine release. Do not use the latest template to repair a failed latest revision.

If the shell exits, start Bash again with `set -eo pipefail`. Set `BASELINE` to the saved path. Reload `SOURCE` and `OLD_IMAGE` from that file with the two `jq` commands above. Restore `IMAGE` from the target digest. Never overwrite the original baseline with the failed deployment.

Run [the Google start check](#check-google-sign-in-start) before rollout. Complete Google sign-in and [verify paid access](#verify-authentication-and-signed-access) with a production test account. Record the results with the source revision. If either fails, investigate before shipping unrelated changes.

## Step 1 — Build the Docker Image

Review the backend changes. Build and test the exact source you intend to ship. ACR builds the local files you supply, including uncommitted changes. Use the same checkout for migrations.

```bash
git status --short -- backend
(cd backend && npm ci && npm run build)
TAG="api-$(date -u +%Y%m%d%H%M%S)-$(git rev-parse --short HEAD)"
ACR=autoxacrebd8a960
```

Choose one build method. Use a fresh tag for every attempt. Never reuse `latest`.

### Option A. Build in Azure

Copy only the inputs used by [the API Dockerfile](../backend/Dockerfile). This excludes local credentials, test files, and build output.

```bash
CONTEXT=$(mktemp -d)
cp -R backend/{Dockerfile,package.json,package-lock.json,tsconfig.json,src,drizzle} "$CONTEXT/"
az acr build --registry "$ACR" --image "dco-api:$TAG" --platform linux/amd64 "$CONTEXT"
```

### Option B. Build with Docker Desktop

```bash
az acr login --name "$ACR"
docker buildx build --platform linux/amd64 --push \
  --tag "$ACR.azurecr.io/dco-api:$TAG" backend
```

## Step 2 — Verify Image Exists in ACR

Resolve the tag to a digest with [Azure CLI](https://learn.microsoft.com/cli/azure/acr/repository#az-acr-repository-show). Use the digest in every rollout step.

```bash
DIGEST=$(az acr repository show --name "$ACR" --image "dco-api:$TAG" --query digest -o tsv)
[[ "$DIGEST" =~ ^sha256:[0-9a-f]{64}$ ]] || { echo "STOP: invalid digest"; exit 1; }
IMAGE="$ACR.azurecr.io/dco-api@$DIGEST"
printf 'Target image %s\n' "$IMAGE"
```

If the digest matches `$OLD_IMAGE`, stop. There is no image change to deploy. For an intentional configuration change, use [the configuration procedure](#change-configuration-deliberately).

## Step 2.5 — Apply migrations (out of band)

Run the compiled migration runner before every backend release, even when the diff adds no SQL. The runner validates the ledger and applies pending migrations once. Production sets `DB_MIGRATE_ON_START=off`. Read [the database boundary](security-database-boundary.md) and [the baseline procedure](database-baseline.md) before changing schema.

The database server hosts both `dco` and `dco_baseline`. Use the **baseline** migration secret. Never fall back to the legacy `database-url` or use an administrator credential for the API. The block below checks the URL before starting the runner. It keeps credentials out of shell arguments, console output, and shell history.

```bash
(
  cd backend
  node --input-type=module <<'NODE'
import { execFileSync } from 'node:child_process';
const options = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] };
try {
  const url = execFileSync('az', [
    'containerapp', 'secret', 'show', '-g', 'dco-rg', '-n', 'dco-api-24739',
    '--subscription', 'ebd8a960-72c8-4898-af1b-c9881be9a4bc',
    '--secret-name', 'database-url-baseline', '--query', 'value', '-o', 'tsv',
    '--only-show-errors',
  ], options).trim();
  const target = new URL(url);
  if (!['postgres:', 'postgresql:'].includes(target.protocol) ||
      target.hostname !== 'autox-pg-hk-ebd8a960.postgres.database.azure.com' ||
      target.pathname !== '/dco_baseline' || target.username !== 'dcoadmin' ||
      target.searchParams.has('host') || target.searchParams.has('database') ||
      target.searchParams.has('user')) {
    throw new Error();
  }
  execFileSync('npm', ['run', 'db:migrate:compiled'], {
    ...options, env: { ...process.env, DATABASE_URL: url },
  });
  console.log('Migration check passed for dco_baseline.');
} catch {
  console.error('STOP: verify migration credentials, target, network access and ledger privately.');
  process.exitCode = 1;
}
NODE
)
```

If the migration host cannot reach PostgreSQL, use an approved job inside Azure with the same release and target checks. Do not proceed until the runner succeeds.

## Step 3 — Deploy to Container Apps

First complete the [serving revision checks](#capture-the-serving-revision) and [migrations](#step-25--apply-migrations-out-of-band). Choose **one** deployment method. Single revision mode can switch traffic as soon as Azure marks the revision ready.

### Inspect the serving revision

```bash
az containerapp revision list -g dco-rg -n dco-api-24739 \
  --query '[].{revision:name,active:properties.active,health:properties.healthState,traffic:properties.trafficWeight,image:properties.template.containers[0].image}' -o table
az containerapp show -g dco-rg -n dco-api-24739 \
  --query '{latest:properties.latestRevisionName,ready:properties.latestReadyRevisionName,mode:properties.configuration.activeRevisionsMode}' -o table
```

If traffic is split, stop and identify the approved source and traffic plan. If the latest revision failed, inspect the healthy revision receiving traffic. Use that revision as the portal source for recovery. Resolve the mismatch and capture a fresh baseline before using the CLI.

### Deploy in the portal

**For the current production API, use [Deploy with the CLI](#deploy-with-the-cli).** The app uses the ACR token `autox-runtime-pull` through the existing `registry-pull` secret. The portal's Azure Container Registry form can list tags yet disable **Save** because registry admin access is disabled and the app has no managed identity. Cancel the edit and leave authentication unchanged. Do not enable admin access, assign an identity, or replace the pull credential to publish an image.

Use the portal steps below only if the editor preserves the existing registry authentication.

1. Open **Container Apps** → **dco-api-24739** → **Revisions and replicas** in `dco-rg`.
2. Select the revision named by `$SOURCE`. Confirm that it serves 100% of traffic. Create a new revision from that source.
3. Edit the existing API container. Keep the registry and repository. Select the unique tag from Step 1 or enter the digest if supported.
4. Review the inherited environment and secret references against [the production checks](#check-production-configuration-before-and-after-rollout). Cancel if anything else changed.
5. Choose a unique revision suffix. Create the revision. If the portal stores a tag, repeat the registry lookup in Step 2. Stop if the digest changed. Set `IMAGE="$ACR.azurecr.io/dco-api:$TAG"` for Step 4 only if the revision stores that exact tag.

### Deploy with the CLI

The command inherits the latest template. Recheck the source immediately before the update. Stop if another release started or the baseline changed. Coordinate releases so only one operator updates the app.

```bash
node docs/check-api-release.mjs "$BASELINE" "$OLD_IMAGE" |
  jq -e --arg source "$SOURCE" '.revision == $source'
az containerapp update -g dco-rg -n dco-api-24739 \
  --subscription ebd8a960-72c8-4898-af1b-c9881be9a4bc \
  --image "${IMAGE:?Complete Step 2 first}" --only-show-errors -o none
```

Never add environment flags to an image-only release. Do not submit full container, environment, or secret arrays through ARM, YAML, or Bicep. Never use `--replace-env-vars` or `--remove-all-env-vars`. See [Microsoft's revision guide](https://learn.microsoft.com/azure/container-apps/revisions-manage).

### Change configuration deliberately

Skip this section for image releases. For a configuration-only change, capture a new baseline. Record the approved setting names, intended behavior, and rollback plan. Keep the serving image unchanged.

1. For a new credential, add a separate app secret or Key Vault reference in **Secrets**. Keep the old name and value available for rollback. Never paste credentials into a command, ticket, or chat.
2. Recheck the source as in the CLI procedure. Use [`--set-env-vars`](https://learn.microsoft.com/cli/azure/containerapp#az-containerapp-update) for only the approved names. Use `NAME=secretref:secret-name` for a credential. In the portal choose **Reference a secret**.
3. Verify the new revision as in Step 4. Pass the exact approved names after the expected image. Check the intended behavior separately.
4. Secret changes apply at app scope. They do not create a revision by themselves. For intentional rotation, follow [Microsoft's secret update procedure](https://learn.microsoft.com/azure/container-apps/manage-secrets). A rollback cannot restore an overwritten secret value. Keep rollback references valid.

Example for **an approved change to one nonsecret setting only**. Set `SETTING` and `NEW_VALUE` in the current Bash session. Do not run this example to deploy a new image.

```bash
node docs/check-api-release.mjs "$BASELINE" "$OLD_IMAGE" |
  jq -e --arg source "$SOURCE" '.revision == $source'
az containerapp update -g dco-rg -n dco-api-24739 \
  --subscription ebd8a960-72c8-4898-af1b-c9881be9a4bc \
  --set-env-vars "${SETTING:?Missing approved setting}=${NEW_VALUE:?Missing approved value}" \
  --only-show-errors -o none
```

After the new revision takes traffic, run `node docs/check-api-release.mjs "$BASELINE" "$OLD_IMAGE" "$SETTING"`. A changed required reference needs an explicit review of the checker and the table below before rollout. Never bypass a failure by allowing unrelated names.

### Check production configuration before and after rollout

The table lists critical checks. It is incomplete by design. Preserve all other settings, including future additions.

| Area | Required checks |
|---|---|
| Google | Nonempty `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` → `google-client-secret`, and `PUBLIC_API_URL=https://api.autoxmm.com/v1`. |
| Signed access | `LICENSE_KID` matches [the mobile keyring](../mobile/assets/license_keys.json), currently `lic-2026-10-23`. `LICENSE_ED25519_KEY` → `license-ed25519-key`. |
| Database | `APP_ENV=prod`, `DB_MIGRATE_ON_START=off`, and `DATABASE_URL` → `database-url-app-baseline` for `dco_app` on `dco_baseline`. |
| Billing and Apple sign-in | Preserve [Play billing](google-play-subscriptions.md), Apple billing, Apple sign-in, package IDs, audiences, service accounts, certificates, and sales switches. |
| Other services | Preserve JWT, media signing, blob storage, CORS origins, mail, verification, and recovery settings. Every referenced secret must exist. |

If Google settings are missing, use [the Google recovery procedure](auth-provider-setup.md#restore-google-sign-in-in-production). Restore the signing key that matches the deployed mobile keyring. Never generate a replacement key as a release repair.

## Step 4 — Wait and Verify

### Check revision status

Wait for the intended revision to be healthy, running, and serving 100% of traffic. For an image release, run the following comparison.

```bash
node docs/check-api-release.mjs "$BASELINE" "$IMAGE" |
  jq -e --arg source "$SOURCE" 'select(.revision != $source)'
```

The checker rereads the original revision and compares every environment entry, including secret references. It checks the target image and detects missing app secret names. It cannot verify secret contents or the signed license. If Azure is still provisioning, inspect revision status and wait. Do not issue another update to retry a check.

### Check health endpoints

```bash
curl -fsS --max-time 15 https://api.autoxmm.com/v1/health | jq -e '.status == "ok"'
curl -fsS --max-time 15 https://api.autoxmm.com/v1/ready | jq -e '.status == "ready"'
```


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

### Verify authentication and signed access

1. On a device with real production authentication, complete **Continue with Google**. Verify that the expected account opens.
2. Refresh **Plans & subscriptions** on a known paid test account. Check the current plan and Garage limits after a fresh license fetch. Cached access alone cannot prove issuance.
3. Verify that the mobile keyring accepts the fresh signed license from `GET /v1/me/license`. Never log authorization headers, license tokens, or the response body.
4. Test the changed feature with disposable test data. For document renewal, replace a test attachment, sync, and refresh storage. Verify that linked records remain. Confirm the previous file no longer counts toward usage unless another record still uses it.

Record the source and target revision names, image digest, traffic, migration result, changed setting names, and test outcomes. Report an unverified check as pending. Do not declare success on health alone.

## Troubleshooting

### Rollback to a previous revision

If the new revision fails before it receives traffic, confirm the old revision still serves requests. Stop further releases. If production checks fail after cutover, use the captured source revision and image.

1. Confirm the previous API supports the current database schema. If incompatible, stop and plan a forward fix. Never reverse migrations automatically.
2. In **Revisions and replicas**, copy the captured known-good revision. Verify its original environment, secret references, and image digest. If the source used a tag, verify that tag still resolves to the original digest.
3. Create the recovery revision with a unique suffix. Keep single revision mode. Never copy settings from a failed latest revision.
4. Run `node docs/check-api-release.mjs "$BASELINE" "$OLD_IMAGE"`. Repeat health, Google sign-in, and signed access checks before closing the incident.

### Diagnose startup or image pull failures

Check the intended revision's system events in the portal. Record only the event category and revision name. Verify the image digest, registry, identity, and pull permissions. Avoid automatic role assignments, firewall changes, and infrastructure redeployment.

### Verify the runtime database role

Use an approved database session connected to `dco_baseline`. Check the active connections after an API request. Expect the API to use `dco_app`. Investigate unexpected administrator connections. Do not test privileges by changing production tables.

```sql
SELECT datname, usename, count(*)
FROM pg_stat_activity
WHERE datname = current_database()
GROUP BY datname, usename;
```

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

## Trip Log and Fleet Routes rollout

Trip execution is included in the baseline. Apply pending migrations with the migration role before releasing the new portals or mobile app. Release the API before the Driver client so route assignments and events use the new endpoints.

For the optional GPS pilot, configure `TRIP_GPS_ENABLED=on` on the API and build the mobile release with `--dart-define=DCO_TRIP_GPS=true`. The driver opts in per trip. Android and iOS need location permission on the device. Verify start and finish in airplane mode, a screen lock, denied or revoked permission, interruption and resume, batch upload after reconnect, and removal of a track. Use a test trip and test fleet before broader rollout.
