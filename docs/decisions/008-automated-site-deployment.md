# 008 – Deploy the portfolio site automatically from main

**Date:** 12-14-2026

## Context

Updating the portfolio site took two manual steps from my laptop: `aws s3 sync` to upload the files, then a CloudFront invalidation to clear cached copies. Manual steps are easy to forget (especially the invalidation), depend on my laptop and SSO session, and leave no record of what was deployed when.

## Decision

- A GitHub Actions workflow (`deploy-site.yml`) deploys the site whenever changes to `site/` (or the workflow itself) are merged into `main`. It can also be run manually.
- The workflow syncs `site/` to the S3 bucket with `--delete`, so removed files are also removed from the bucket, then invalidates the CloudFront cache.
- It authenticates with OIDC using a dedicated IAM role, `github-actions-site-deploy`, defined in `portfolio/` next to the resources it deploys to. It reuses the GitHub identity provider from `foundation/` via a data source.
- **Trust policy:** `StringEquals` on the audience and on the exact subject `repo:Prince-Ampomah@50223607/relivio-cloud@1476256879:ref:refs/heads/main`. Only workflows running from the `main` branch of this repository can assume the role.
- **Permissions:** `s3:ListBucket` on the site bucket, `s3:PutObject` and `s3:DeleteObject` on its objects, and `cloudfront:CreateInvalidation` on the site distribution only. No wildcards in resources.

## Why

- **Two roles, two jobs:** the plan role can read everything but change nothing, and runs on any pull request. The deploy role can change things, but only one bucket and one distribution, and only from reviewed code on `main`.
- **Branch restriction:** without it, anyone working on an unreviewed branch could push unfinished changes to the live site.
- **Reliability:** the invalidation always runs, and each deployment is logged in the Actions tab.
- **No stored credentials:** like the plan role, the deploy role uses short-lived OIDC credentials.

## Verification

- Merging a change to `site/index.html` into `main` triggered the workflow, and the change appeared on the live site with no manual steps.
- **Negative test:** running the workflow manually from a non-main branch failed at the role-assumption step with "Not authorized to perform sts:AssumeRoleWithWebIdentity", confirming the trust policy blocks branches other than `main`.

## Consequences

- The site is updated through the normal branch, pull request, review and merge flow.
- The plan workflow currently checks only `foundation/`. It should be extended to cover every Terraform folder before Phase 1.
- Infrastructure changes (`terraform apply`) are still run locally. An apply workflow can be added later using the same main-only pattern.