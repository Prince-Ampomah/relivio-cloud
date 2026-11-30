## 004 – Use IAM Identity Center for daily access
**Date:** 11-22-2026
**Decision:** Daily work uses an IAM Identity Center user (in the Admins group, AdministratorAccess permission set, 4-hour sessions). The IAM admin user is kept as a break-glass account with MFA and no access keys. Root is used only for root-only tasks.
**Why:** Identity Center issues temporary credentials that expire automatically, so there are no long-lived keys to leak. Access is managed through groups and permission sets, so adding or removing a person is one change.
**Notes:** Assigned access to the Admins group, not the individual user, so access follows group membership.
