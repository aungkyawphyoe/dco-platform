# Azure Deployment Plan

## AutoX production restoration

**Restoration status:** Public HTTPS verified for `api`, `admin`, `fleet`, and `www` with Azure-managed certificates. The apex redirect resolves to the marketing homepage over HTTPS. Public Google OAuth initiation, provider sign-in page, and cancellation callback passed. A real account sign-in from AutoX is pending. Target Microsoft Azure Sponsorship (ModernWork), subscription `ebd8a960-72c8-4898-af1b-c9881be9a4bc`. Apps run in Southeast Asia and the PostgreSQL server is in East Asia.

1. Confirm the new subscription is enabled and the signed-in account can provision resources and assign the runtime roles. Use Southeast Asia as the proposed region. The old Visual Studio Enterprise subscription is disabled.
2. Use the committed fresh-schema release `60a383197bbcde5b4507f5f5c0d9e0ddb7d6a4d4` for the API, Admin Web, Fleet Portal, and marketing site. Verify the four Azure builds. Mobile publication remains a separate release with on-device upgrade and fresh-install checks.
3. Provision Container Apps, ACR, PostgreSQL 16, private Blob storage, and Azure Communication Services Email. Apply the new migration lineage to `dco_baseline` from the matching release before starting the API. Grant `dco_app`, use its own app-level connection reference, and preserve the earlier `dco` database with its matching revision for recovery. Old test database rows are excluded by request.
4. Configure Google OAuth from the existing Google Cloud project, reuse the verified `lic-2026-10-23` license-signing key, and provision new application credentials in the new subscription. Reuse the existing public hostnames. Keep secret values out of this file and logs.
5. Validate the target infrastructure, app configuration, health and readiness, portal access, Google OAuth, signed subscription access, email, and media. Prepare Azure custom domains and certificates and coordinate Cloudflare cutover. Verify all public endpoints after switching traffic.

### Restoration evidence

- The encrypted recovery image passed its SHA-256 check.
- The recovery baseline is available in Git. The earlier isolated rehearsal passed fresh PostgreSQL migrations and API health and readiness. Admin and Fleet builds require a retry with access to their font dependencies.
- The new subscription contains `dco-rg`, the `autox-prod-env` Container Apps environment, `autoxacrebd8a960` private registry, the `dco-media` Blob container, and Azure Communication Services linked to an Azure-managed test sender.
- Azure built all four images as `restore-29aad73`. The site homepage and both portal login pages returned HTTP 200 on their Azure origin URLs. The API Container App has an internal placeholder and awaits Google OAuth configuration and the fresh database.
- The signed-in principal cannot assign Azure roles. The frontends pull images with a registry-scoped, read-only credential. The created Key Vault awaits permission assignment.
- Azure rejected the Southeast Asia PostgreSQL `Standard_B1ms` and `Standard_B2s` requests with `SkuNotAvailable`. The East Asia B1ms fallback `autox-pg-hk-ebd8a960` provisioned successfully with PostgreSQL 16. Compiled migrations and the restricted `dco_app` grants passed against `dco`. The users table is empty. Production cutover needs approved runtime database connectivity and OAuth verification.
- The owner confirmed the repository's new schema lineage is the intended deployment target. Azure created `dco_baseline` separately and accepted the four matching ACR builds. The legacy API revision recovered after PostgreSQL firewall provisioning. The fresh revision uses `database-url-app-baseline`, which preserves the existing database reference for older revisions.
- The `dco_baseline` ledger contains `0000_baseline.sql` and `0001_unified_work_order_intake.sql`. A repeat migration preserved the ledger. The restricted role verified four plans, seventeen maintenance catalog entries, one currency control row, and zero users after baseline setup.
- All four `baseline-60a3831` revisions are ready. API health, readiness and pricing, the marketing homepage, and both portal login pages returned HTTP 200. Google OAuth start returned the production callback with PKCE. A disposable Standard subscription returned a license that verified against the mobile keyring. The temporary account and subscription were removed.

## Original Phase 1 plan

> **Status:** Approved

Generated: 2026-08-21

This slice produces deployable IaC and a Container Apps API. It does **not** run `azd up`. Subscription and region are `azd` parameters supplied at first deploy.

---

## 1. Project Overview

**Goal:** Host the DCO Phase 1 REST API (`/v1`) on Azure Container Apps with PostgreSQL, Blob, Key Vault, and ACS Email. Owner + admin JWT audiences only.

**Path:** Add Components (monorepo already exists; `backend/` is new)

---

## 2. Requirements

| Attribute | Value |
|-----------|-------|
| Classification | Development (deployable; prod SKUs parameterized) |
| Scale | Small |
| Budget | Cost-Optimized |
| **Subscription** | Not bound in this slice. Set with `azd env` at first deploy. |
| **Location** | Parameter `location` (default `eastasia`). Confirm at first deploy. |

---

## 3. Components Detected

| Component | Type | Technology | Path |
|-----------|------|------------|------|
| dco-api | API | Fastify / TypeScript / Node 22 | `backend/` |
| Flutter owner app | Mobile | Flutter | `mobile/` (not deployed by this IaC) |
| Web admin | Frontend | Not chosen | `web/` (not in this slice) |

---

## 4. Recipe Selection

**Selected:** AZD + Bicep

**Rationale:** Grilling chose Bicep + `azd` as the Azure Prepare path. One Container App service, no Terraform.

---

## 5. Architecture

**Stack:** Containers

### Service Mapping

| Component | Azure Service | SKU |
|-----------|---------------|-----|
| dco-api | Container Apps | Consumption, 0.5 vCPU / 1Gi, min replicas 1 |
| Images | Container Registry | Basic |
| Database | PostgreSQL Flexible Server | Burstable B1ms, PostgreSQL 16 |
| Media | Storage Account (Blob) | Standard LRS, private container |
| Email | Communication Services | Email |
| Secrets | Key Vault | Standard |
| Identity | System-assigned MI on the Container App | n/a |

### Supporting Services

| Service | Purpose |
|---------|---------|
| Log Analytics | Centralized logging |
| Application Insights | Monitoring & APM |
| Key Vault | JWT secrets, DB URL, mail, blob |
| Managed Identity | ACR pull, Key Vault, Blob |

---

## 6. Provisioning Limit Checklist

Quota CLI was not run: no subscription is attached in this slice. Figures below are **public Azure default limits** (docs), used so this plan has no empty cells. Re-check with `az quota` against the real subscription before first `azd up`.

| Resource Type | Number to Deploy | Total After Deployment | Limit/Quota | Notes |
|---------------|------------------|------------------------|-------------|-------|
| Microsoft.App/managedEnvironments | 1 | 1 | 15 per region (typical default) | Docs: Container Apps environments. Re-verify on subscribe. |
| Microsoft.App/containerApps | 1 | 1 | 200 per environment | Docs: Container Apps. |
| Microsoft.ContainerRegistry/registries | 1 | 1 | 100 Basic per subscription | Docs: ACR. |
| Microsoft.DBforPostgreSQL/flexibleServers | 1 | 1 | 50 per region (typical) | Docs: PostgreSQL Flexible. |
| Microsoft.Storage/storageAccounts | 1 | 1 | 250 per region | Official ARM limits. |
| Microsoft.KeyVault/vaults | 1 | 1 | 1000 per subscription | Official Key Vault limits. |
| Microsoft.Communication/communicationServices | 1 | 1 | 1000 per subscription | ACS docs. |
| Microsoft.OperationalInsights/workspaces | 1 | 1 | 5000 per subscription | Log Analytics docs. |
| Microsoft.Insights/components | 1 | 1 | Subscription-level App Insights | Docs. |

**Status:** Within published defaults for an empty subscription. Confirm before first deploy.

---

## 7. Execution Checklist

### Phase 1: Planning
- [x] Analyze workspace
- [x] Gather requirements
- [x] Confirm subscription and location with user (deferred: parameterized; this slice does not deploy)
- [x] Prepare resource inventory
- [x] Fetch quotas (docs defaults; live quota CLI at first deploy)
- [x] Scan codebase
- [x] Select recipe
- [x] Plan architecture
- [x] **User approved this plan** (grilling + attached implementation plan)

### Phase 2: Execution
- [x] Research components
- [x] Generate infrastructure files
- [x] Generate application configuration
- [x] Generate Dockerfiles
- [ ] Update plan status to "Ready for Validation" — **not in this slice** (no azure-validate / azure-deploy)

### Phase 3: Validation
- [ ] Out of this slice

### Phase 4: Deployment
- [ ] Out of this slice (`azd up` later)

---

## 7. Validation Proof

Not run. This slice does not invoke azure-validate or azure-deploy.

---

## 8. Files to Generate

| File | Purpose | Status |
|------|---------|--------|
| `.azure/deployment-plan.md` | This plan | done |
| `azure.yaml` | AZD configuration | done |
| `infra/main.bicep` | Subscription-scoped RG + modules | done |
| `infra/app.bicep` | Container Apps, PostgreSQL, Blob, Key Vault, ACS | done |
| `backend/Dockerfile` | Container build | done |

---

## 9. Next Steps

> Current: Execution (app + IaC in repo; no cloud provision)

1. Implement Fastify API in `backend/`.
2. Write Bicep + `azure.yaml` + Dockerfile.
3. Later: `azd env new`, set subscription/location, `azd up`.
