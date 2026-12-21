# AGENTS.md - platform-registry

Follow the shared [delivery workflow](https://github.com/frasermolyneux/.github/blob/main/docs/delivery-workflow.md).

This repository owns the shared Azure Container Registry used for platform Bicep modules and the module sources published to it. Terraform manages registry infrastructure; GitHub Actions and PowerShell publish versioned Bicep modules.

## Key locations

- `terraform/` - registry infrastructure and `platform-workloads` remote state.
- `modules/*/main.bicep` - published module sources.
- `modules/*/version.json` - NerdBank.GitVersioning scope and version.
- `scripts/Publish-BicepModuleToAcr.ps1` - module publication.
- `.github/workflows/` - infrastructure deployment and module publishing.

## Validation

For documentation or Copilot-configuration-only changes:

```pwsh
git diff --check
```

For Terraform changes:

```pwsh
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false -lockfile=readonly
terraform -chdir=terraform validate
```

For a changed module:

```pwsh
az bicep lint --file modules/<name>/main.bicep
az bicep build --file modules/<name>/main.bicep
```

Run a state-backed plan only for registry infrastructure changes, using matching `dev` or `prd` backend and tfvars files.

## Guardrails

- Preserve the [PR event matrix](README.md#pull-request-checks). Keep label triggers in PR Controls, outside the source check suite. A `run-prd-plan` addition must verify the latest non-draft source `bicep-validation` for the exact test merge with job-only `actions: read`, without checkout, OIDC, Dev work or a rebuild in the verifier. Keep the PR Verify run name and the real `terraform-plan-dev` result on source events only.
- Dev is ephemeral. Check [scheduled teardown and deployment triggers](README.md#registry-lifecycle) before treating absence as drift or requesting an apply.
- Preserve the boundary between registry infrastructure and module publication.
- Module versions come from `version.json` and git history; do not add `metadata.json`.
- Preserve the `platform-workloads` remote-state contract.
- ACR deletion, SKU, retention, networking, or permission changes can affect all module consumers.
- Use OIDC or managed identity; never add credentials.
- Commit each root's `.terraform-version` and `.terraform.lock.hcl`. Select the exact root CLI pin before invoking Terraform; normal initialization uses `-lockfile=readonly`. Regenerate provider selections only in a reviewed dependency-update PR; never commit state, plans, or `.terraform/`.

See [README.md](README.md) and the workflows beside the publishing script.
