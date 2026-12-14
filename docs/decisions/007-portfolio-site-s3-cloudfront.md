# 007 – Host the portfolio site on private S3 behind CloudFront

**Date:** 12-13-2026

## Context

I need a public portfolio site to present my projects and link to their write-ups. It should be fast worldwide, served over HTTPS, cheap to run, and secure. The site is static (HTML/CSS), so no servers are needed.

## Decision

- Site files are stored in a **private S3 bucket** with all public access blocked.
- **CloudFront** serves the site to visitors, using the default `cloudfront.net` domain and certificate for HTTPS.
- **Origin Access Control (OAC)** lets CloudFront read from the bucket. The bucket policy allows `s3:GetObject` only to the CloudFront service, and only when the request comes from this specific distribution (`AWS:SourceArn` condition).
- Viewers on HTTP are redirected to HTTPS. Caching uses AWS's managed `CachingOptimized` policy, with compression on.
- `PriceClass_100` (North America and Europe edge locations) keeps costs at the lowest tier.
- Infrastructure lives in `portfolio/` (state at `portfolio/terraform.tfstate`); site content lives separately in `site/`, because content changes far more often than infrastructure.
- No custom domain for now. One can be added later with Route 53 and an ACM certificate without rebuilding.

## Why

- **Security:** the bucket is never public. Visitors can only reach content through CloudFront, and the `SourceArn` condition stops any other CloudFront distribution from reading the bucket.
- **Performance:** content is cached at edge locations close to visitors instead of being fetched from Ohio every time.
- **Cost:** a static site on S3 and CloudFront costs almost nothing at portfolio traffic levels, and there are no servers to patch.
- **The alternative considered:** S3 static website hosting with a public bucket is simpler, but it doesn't support HTTPS on its own and requires the bucket to be public.

## Verification

- The CloudFront URL serves the page over HTTPS.
- The direct S3 object URL returns `AccessDenied` even though the file exists, confirming the bucket is private and only reachable through CloudFront.

## Troubleshooting notes

- **Upload path:** `aws s3 sync site/ ...` failed from inside `portfolio/` because `site/` is a relative path. The source path depends on the current folder: `site/` from the repo root, `../site/` from `portfolio/`, `.` from inside `site/`. Commands that only use AWS IDs (like invalidations) work from any folder.
- **Changes not appearing:** after updating the page, the old version kept showing. There are three layers of copies to check: S3 (did the new file upload?), CloudFront's edge cache (create an invalidation for `/*`), and the browser's cache (test in an incognito window). Here, the new file hadn't actually been uploaded the first time. Uploading it and then invalidating fixed it.

## Consequences

- Updating the site currently takes two manual steps: sync to S3, then invalidate CloudFront. The next step is a GitHub Actions deployment, using a narrowly scoped OIDC role, that does both automatically when changes are merged to `main`.