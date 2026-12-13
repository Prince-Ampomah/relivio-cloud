# relivio-cloud

AWS infrastructure for Relivio, a Flutter pain-tracking app, built with Terraform as a hands-on Solutions Architect portfolio project.

## Current status
Phase 0 – Account foundation (in progress)

## Repository layout
- `bootstrap/` – creates the S3 bucket that stores Terraform state
- `docs/decisions/` – architecture decision records

## Decision log
- [001 – Use root only for root-only tasks](docs/decisions/001-root-only-for-root-tasks.md)
- [002 – Remove redundant IAM policies](docs/decisions/002-remove-redundant-iam-policies.md)
- [003 – Remove idle resources and set a budget](docs/decisions/003-remove-idle-resources-and-budget.md)
- [004 – Use IAM Identity Center for daily access](docs/decisions/004-identity-center-for-daily-access.md)
- [005 – Store Terraform state remotely in S3](docs/decisions/005-terraform-remote-state-s3.md)
- [006 – Connect GitHub Actions to AWS with OIDC](docs/decisions/006-github-actions-oidc.md)