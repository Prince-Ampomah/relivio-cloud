## 005 – Store Terraform state remotely in S3
**Date:** 11-29-2026
**Decision:** Terraform state lives in a dedicated S3 bucket (versioning, SSE-S3 encryption, public access blocked, prevent_destroy), with S3-native locking (use_lockfile). The bucket is created by a small bootstrap config whose own state was then migrated into the same bucket.
**Why:** Local state can be lost and can't be shared with CI. Versioning allows rollback of a corrupted state; locking prevents two runs from changing state at once.
**Troubleshooting note:** The first plan failed with InvalidClientTokenId because Terraform ran in a terminal without AWS_PROFILE set and fell back to deleted access keys in the default profile. Fixed by setting the profile in the working terminal and removing the old keys.