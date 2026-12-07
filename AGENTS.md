# AutoX Platform

## Production API deployments

- Read the [Azure API deployment runbook](docs/azure-deploy.md#step-3--deploy-to-container-apps) before deploying `dco-api-24739` in `dco-rg`, including when deploying several services together.
- For routine releases, update only the image on the existing Container App. Use the serving revision as the source in the portal. If the latest revision differs from the serving revision, resolve that difference before using an update that inherits the latest template.
- Keep the full container environment and app-level secrets when deploying. Use `--set-env-vars` for targeted configuration changes. Avoid `--replace-env-vars`, full replacement of the environment or secret arrays, and infrastructure reprovisioning as part of an image release.
- Check the required Google OAuth and license-signing settings and secret references before and after rollout. Follow the runbook checks for the serving revision and verify both Google sign-in and signed subscription access. Keep secret values and tokens out of tool output and logs.
