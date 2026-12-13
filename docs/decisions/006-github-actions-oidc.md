# 006 – Connect GitHub Actions to AWS with OIDC

**Date:** 12-12-2026

## Context

Terraform should run automatically from GitHub Actions so every pull request shows what would change in AWS before it is merged. GitHub Actions runs on GitHub's servers, so it needs a way to prove its identity to AWS. The traditional approach is to store long-lived IAM access keys as GitHub secrets, but those keys never expire and are a common cause of breaches if leaked.

## Decision

Use OpenID Connect (OIDC) instead of stored access keys:

- An IAM OIDC identity provider trusts tokens issued by GitHub (`token.actions.githubusercontent.com`, audience `sts.amazonaws.com`).
- An IAM role, `github-actions-terraform-plan`, can be assumed only by workflows from this repository. The trust policy matches the token's audience and its subject claim exactly.
- The role is read-only: AWS-managed `ReadOnlyAccess`, plus an inline policy allowing it to read the Terraform state and create/delete the lock file in the state bucket.
- A GitHub Actions workflow runs `terraform fmt -check`, `init`, `validate` and `plan` on every pull request into `main`.
- All of this is defined in Terraform under `foundation/`, with its state stored at `foundation/terraform.tfstate` in the state bucket.

## Why

- **No long-lived credentials:** each workflow run receives a fresh token and short-lived AWS credentials that expire on their own. Nothing secret is stored in GitHub.
- **Scoped trust:** only this specific repository can assume the role.
- **Least privilege:** the plan role can look but not change anything. A separate, more powerful apply role, limited to the `main` branch, will be added later.
- **Same code, different callers:** the Terraform provider has no hard-coded profile, so the same code works locally (via SSO) and in CI (via OIDC).

## Troubleshooting note

The first workflow run failed with `Not authorized to perform sts:AssumeRoleWithWebIdentity`.

- The workflow did receive a token, so the problem was the role's trust policy rejecting it.
- The repository owner and name in the trust policy matched the repo URL exactly, so a typo was ruled out.
- CloudTrail Event history (filtered on `AssumeRoleWithWebIdentity`) showed the token's actual subject: `repo:Prince-Ampomah@50223607/relivio-cloud@1476256879:pull_request`. GitHub includes immutable numeric IDs for the owner and repository in the subject claim.
- The trust policy expected `repo:Prince-Ampomah/relivio-cloud:*`, so the strings did not match.

**Fix:** updated the trust policy condition to `repo:Prince-Ampomah@50223607/relivio-cloud@1476256879:*`. The immutable IDs are also more secure: if the account or repository were ever renamed, someone who took over the old name could not reuse this trust.

**Lesson:** look up the owner and repository IDs before writing the trust policy (`gh api users/<owner> --jq .id` and `gh api repos/<owner>/<repo> --jq .id`). Avoid loosening the condition with broad wildcards, which could match other accounts. When access is denied, use CloudTrail to see the actual request instead of guessing.

## Consequences

- Pull requests now show a Terraform plan automatically.
- Applying changes is still done locally until an apply role is added.