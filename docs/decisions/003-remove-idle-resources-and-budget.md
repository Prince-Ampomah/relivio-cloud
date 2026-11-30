## 003 – Track down and remove idle resources
**Date:** 11-22-2026
**Context:** The account was costing about $3–4/month with nothing actively running.
**Finding:** The bill showed ~$2.54 under Virtual Private Cloud in US East (Ohio). Expanding it showed public IPv4 address charges. Since Feb 2024, AWS charges 0.005/hour(~3.60/month) for every public IPv4 address, even an unattached Elastic IP.
**Decision:** Released the unused Elastic IP, deleted a leftover AMI, and set up a $10 monthly cost budget with alerts at 50%, 80%, 100% (actual) and 100% (forecasted). Kept the default VPC and its security group, since they cost nothing.
**Why:** Idle resources still cost money. Budgets and anomaly detection catch problems early.
**Takeaway for future designs:** Keep resources in private subnets and give public IPs only to what truly needs them (e.g., a load balancer). It's cheaper and more secure.