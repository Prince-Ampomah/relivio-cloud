## 002 – Remove redundant IAM policies
**Date:** 11-22-2026
**Context:** AdminGroup had AdministratorAccess plus Billing and AWSBillingConductorFullAccess.
**Decision:** Removed Billing and AWSBillingConductorFullAccess. The group now has AdministratorAccess only.
**Why:** AdministratorAccess already covers billing actions. Redundant policies make it harder to tell what actually grants access, which works against least privilege and makes auditing harder.