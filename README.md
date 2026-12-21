# platform-registry

[![Build and Test](https://github.com/frasermolyneux/platform-registry/actions/workflows/build-and-test.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/build-and-test.yml)
[![Code Quality](https://github.com/frasermolyneux/platform-registry/actions/workflows/codequality.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/codequality.yml)
[![Dependabot Auto-Merge](https://github.com/frasermolyneux/platform-registry/actions/workflows/dependabot-automerge.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/dependabot-automerge.yml)
[![Deploy Dev](https://github.com/frasermolyneux/platform-registry/actions/workflows/deploy-dev.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/deploy-dev.yml)
[![Deploy Prd](https://github.com/frasermolyneux/platform-registry/actions/workflows/deploy-prd.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/deploy-prd.yml)
[![Destroy Development](https://github.com/frasermolyneux/platform-registry/actions/workflows/destroy-development.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/destroy-development.yml)
[![Destroy Environment](https://github.com/frasermolyneux/platform-registry/actions/workflows/destroy-environment.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/destroy-environment.yml)
[![PR Verify](https://github.com/frasermolyneux/platform-registry/actions/workflows/pr-verify.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/pr-verify.yml)
[![PR Controls](https://github.com/frasermolyneux/platform-registry/actions/workflows/pr-controls.yml/badge.svg)](https://github.com/frasermolyneux/platform-registry/actions/workflows/pr-controls.yml)

## Overview

This repository provisions and manages the shared Azure Container Registry used for platform Bicep modules. Terraform defines and deploys the registry infrastructure, while module publishing is handled by GitHub Actions workflows. Module versioning is driven by Nerdbank.GitVersioning with per-module version scopes. The stack acts as a central module registry for downstream infrastructure repositories.

## Shared production registry

The production registry is intentionally shared with `portal-server-agent` development deployments. Environment isolation is enforced with separate repositories in the same registry:

- Production: `portal-server-agent`
- Development: `portal-server-agent-dev`

This repository's Terraform grants `AcrPull` to the production and development Container App managed identities and grants `AcrPush` to the `portal-server-agent` Development GitHub Actions OIDC principal at the registry scope only. `platform-workloads` separately grants that development principal `Storage Blob Data Reader` on the production platform-registry Terraform state so it can consume the registry output.

The registry also stores repository-owned bare-metal workload images under the
`workloads/` prefix. Workload GitHub OIDC identities receive `AcrPush`, and
hosting Arc managed identities receive `AcrPull`. These legacy roles apply to
the whole registry; immutable digest promotion and platform policy remain the
boundary preventing a workload repository from selecting unreviewed images.
Registry credentials and GitHub PATs are not used.

## Pull request checks

[PR Verify](.github/workflows/pr-verify.yml) runs on source events (`opened`, `synchronize`, `reopened` or `ready_for_review`). [PR Controls](.github/workflows/pr-controls.yml) handles label additions separately and calls the same jobs only for an eligible request.

| Event | Bicep | Development | Production |
| --- | --- | --- | --- |
| Non-draft source | Lint and build all modules | Plan, or plan and apply with `deploy-dev` (Dependabot always plans only) | Plan after successful Bicep validation if `run-prd-plan` is present |
| Add `run-prd-plan` to a non-draft PR | Verify the latest source validation for this exact test merge; no rebuild | None, even with `deploy-dev` | Plan only if verified |
| Add `deploy-dev` to a non-draft, non-Dependabot PR | Lint and build all modules | Plan and apply after Bicep succeeds | None, even with `run-prd-plan` |
| Draft, other label addition, Dependabot `deploy-dev` addition or any label removal | None | None | None |

Only non-draft source runs report the required `terraform-plan-dev` result. It requires successful Bicep validation and the selected Dev operation. Label runs cannot replace a pending source run or satisfy this check. Feature pushes use distinct check names. If current source validation is missing, pending, skipped or unsuccessful, wait for a successful source run for the same merge before requesting a production plan again. A label is not a production apply.

After queuing, PR Terraform jobs recheck the open, non-draft PR, head and test merge. Dev applies and production plans also require the corresponding label to be present then. Removing a label starts no work and is not a cancellation mechanism: removing and re-adding it on the same merge can leave multiple eligible requests.

PR Controls verifies the latest source attempt before queuing a production plan. Verification and planning are not atomic: a later source rerun on the same merge does not revoke that verification. To retry a label-requested production plan, rerun **all** PR Controls jobs so validation is verified in the same attempt.

PR and feature-push Terraform jobs queue in the shared environment groups without cancelling running work. Deploy and destroy workflows keep their own pending-job policy: a later non-PR request can still displace a pending job. Check its conclusion before retrying.

## Registry lifecycle

[Destroy Development](.github/workflows/destroy-development.yml) is scheduled nightly at 23:55 UTC and can also be dispatched manually. It targets only the Dev backend and tfvars. Dev may be absent after teardown; a Dev plan alone does not restore it. Use the explicit `deploy-dev` path or [Deploy Dev](.github/workflows/deploy-dev.yml) when a Dev deployment is intended.

On `main` pushes, [Deploy Prd](.github/workflows/deploy-prd.yml) detects changes: Dev-relevant Terraform inputs trigger Dev, `terraform/**` triggers production infrastructure, and `modules/**` triggers module publication. Workflow and documentation changes alone trigger none of these operations. The Friday 04:00 UTC production schedule skips Dev, reconciles production and publishes all modules.

## Contributing

Please read the [contributing](CONTRIBUTING.md) guidance; this is a learning and development project.

## Security

Please read the [security](SECURITY.md) guidance; I am always open to security feedback through email or opening an issue.
