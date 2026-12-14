# relivio-cloud

AWS infrastructure for Relivio, a Flutter pain-tracking app, built with Terraform as a hands-on Solutions Architect portfolio project.

**Live Site:** https://d3u75atuzm3kba.cloudfront.net/

## Current status
Phase 0 – Account foundation (completed)

- Account secured: MFA, root used only for root-only tasks, budget and cost anomaly alerts
- Daily access through IAM Identity Center (SSO) with temporary credentials
- Terraform state stored remotely in S3 with versioning, encryption and locking
- GitHub Actions connected to AWS with OIDC, with no stored access keys
- Portfolio site on a private S3 bucket behind CloudFront
- Automatic site deployment from `main` using a narrowly scoped deploy role

Next: Phase 1 – Migrating Relivio from Supabase to AWS

## Repository layout

- `.github/workflows/` – GitHub Actions workflows (Terraform plan on pull requests)
- `bootstrap/` – creates the S3 bucket that stores Terraform state
- `foundation/` – GitHub OIDC identity provider and the read-only Terraform plan role
- `portfolio/` – infrastructure for the portfolio site (S3, CloudFront, Origin Access Control)
- `site/` – the portfolio website files
- `docs/decisions/` – architecture decision records


## Decision log
- [001 – Use root only for root-only tasks](docs/decisions/001-root-only-for-root-tasks.md)
- [002 – Remove redundant IAM policies](docs/decisions/002-remove-redundant-iam-policies.md)
- [003 – Remove idle resources and set a budget](docs/decisions/003-remove-idle-resources-and-budget.md)
- [004 – Use IAM Identity Center for daily access](docs/decisions/004-identity-center-for-daily-access.md)
- [005 – Store Terraform state remotely in S3](docs/decisions/005-terraform-remote-state-s3.md)
- [006 – Connect GitHub Actions to AWS with OIDC](docs/decisions/006-github-actions-oidc.md)
- [007 – Host the portfolio site on private S3 behind CloudFront](docs/decisions/007-portfolio-site-s3-cloudfront.md)
- [008 – Deploy the portfolio site automatically from main](docs/decisions/008-automated-site-deployment.md)
