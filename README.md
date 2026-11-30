# relivio-cloud

# Decision Log – AWS Account Foundation

## 001 – Use root only for root-only tasks
**Date:** 11-22-2026
**Context:** The root user has unrestricted access to the account and can't be limited by IAM policies.
**Decision:** Root is used only for tasks that require it (e.g., enabling IAM access to billing). All other work is done as an IAM admin user. Both root and admin have MFA; root has no access keys.
**Why:** If root credentials were compromised, there would be no way to restrict the damage. Minimizing root use reduces that risk.
**Note learned:** IAM users can't see billing, even with AdministratorAccess, until root activates "IAM user and role access to Billing information" in Account settings. Billing has two locks: the IAM policy and the account setting.

## 002 – Remove redundant IAM policies
**Date:** 11-22-2026
**Context:** AdminGroup had AdministratorAccess plus Billing and AWSBillingConductorFullAccess.
**Decision:** Removed Billing and AWSBillingConductorFullAccess. The group now has AdministratorAccess only.
**Why:** AdministratorAccess already covers billing actions. Redundant policies make it harder to tell what actually grants access, which works against least privilege and makes auditing harder.

## 003 – Track down and remove idle resources
**Date:** 11-22-2026
**Context:** The account was costing about $3–4/month with nothing actively running.
**Finding:** The bill showed ~$2.54 under Virtual Private Cloud in US East (Ohio). Expanding it showed public IPv4 address charges. Since Feb 2024, AWS charges 0.005/hour(~3.60/month) for every public IPv4 address, even an unattached Elastic IP.
**Decision:** Released the unused Elastic IP, deleted a leftover AMI, and set up a $10 monthly cost budget with alerts at 50%, 80%, 100% (actual) and 100% (forecasted). Kept the default VPC and its security group, since they cost nothing.
**Why:** Idle resources still cost money. Budgets and anomaly detection catch problems early.
**Takeaway for future designs:** Keep resources in private subnets and give public IPs only to what truly needs them (e.g., a load balancer). It's cheaper and more secure.


## 004 – Use IAM Identity Center for daily access
**Date:** 11-22-2026
**Decision:** Daily work uses an IAM Identity Center user (in the Admins group, AdministratorAccess permission set, 4-hour sessions). The IAM admin user is kept as a break-glass account with MFA and no access keys. Root is used only for root-only tasks.
**Why:** Identity Center issues temporary credentials that expire automatically, so there are no long-lived keys to leak. Access is managed through groups and permission sets, so adding or removing a person is one change.
**Notes:** Assigned access to the Admins group, not the individual user, so access follows group membership.

## 005 – Store Terraform state remotely in S3
**Date:** 11-29-2026
**Decision:** Terraform state lives in a dedicated S3 bucket (versioning, SSE-S3 encryption, public access blocked, prevent_destroy), with S3-native locking (use_lockfile). The bucket is created by a small bootstrap config whose own state was then migrated into the same bucket.
**Why:** Local state can be lost and can't be shared with CI. Versioning allows rollback of a corrupted state; locking prevents two runs from changing state at once.
**Troubleshooting note:** The first plan failed with InvalidClientTokenId because Terraform ran in a terminal without AWS_PROFILE set and fell back to deleted access keys in the default profile. Fixed by setting the profile in the working terminal and removing the old keys.