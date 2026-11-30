## 001 – Use root only for root-only tasks
**Date:** 11-22-2026
**Context:** The root user has unrestricted access to the account and can't be limited by IAM policies.
**Decision:** Root is used only for tasks that require it (e.g., enabling IAM access to billing). All other work is done as an IAM admin user. Both root and admin have MFA; root has no access keys.
**Why:** If root credentials were compromised, there would be no way to restrict the damage. Minimizing root use reduces that risk.
**Note learned:** IAM users can't see billing, even with AdministratorAccess, until root activates "IAM user and role access to Billing information" in Account settings. Billing has two locks: the IAM policy and the account setting.