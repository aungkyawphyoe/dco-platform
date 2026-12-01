# Azure infrastructure

## Navigate

- Start with `main.bicep` for subscription scope and the resource group. Use `app.bicep` for API resources and `acr-pull-role.bicep` for registry pull permissions.
- Check the root `azure.yaml` for the Azure Developer CLI service. It declares the backend API. Use the [deployment guide](../docs/deployment.md) for the separately deployed portals and site.
- Keep parameter values as environment references in `main.parameters.json`. Database runtime grants live in `sql/app-role.sql`. Follow the [secrets contract](../docs/environment-secrets.md) and the [database role boundary](../docs/security-database-boundary.md) when changing credentials or privileges.

## Validate

- From `infra/`, compile with `az bicep build --file main.bicep --stdout`. This checks the entry point and its modules locally.
- For a requested deployment, use the [Azure runbook](../docs/azure-deploy.md). Confirm the subscription and environment before any cloud validation or rollout.
