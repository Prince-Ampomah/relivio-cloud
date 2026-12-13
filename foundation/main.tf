terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "relivio-tfstate-242520000012"
    key          = "foundation/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

locals {

  # Find IDs with: gh api users/<owner> --jq .id
  # and: gh api repos/<owner>/<repo> --jq .id
  # GitHub's OIDC subject now includes these immutable IDs.
  github_owner    = "Prince-Ampomah"
  github_owner_id = "50223607"
  github_repo     = "relivio-cloud"
  github_repo_id  = "1476256879"
  state_bucket    = "relivio-tfstate-242520000012"
}

# 1. Tell AWS to trust ID badges printed by GitHub
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# 2. The front desk's rulebook: who may receive this keycard
data "aws_iam_policy_document" "github_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    # The badge must be meant for AWS
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # The badge must come from MY repo only
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${local.github_owner}@${local.github_owner_id}/${local.github_repo}@${local.github_repo_id}:*"]
    }
  }
}

# 3. The keycard itself
resource "aws_iam_role" "github_plan" {
  name               = "github-actions-terraform-plan"
  assume_role_policy = data.aws_iam_policy_document.github_trust.json
}

# 4a. Rooms it can open: look at everything, change nothing
resource "aws_iam_role_policy_attachment" "readonly" {
  role       = aws_iam_role.github_plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# 4b. Plus: read the state file and create the lock file
data "aws_iam_policy_document" "state_access" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${local.state_bucket}"]
  }

  statement {
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::${local.state_bucket}/*"]
  }
}

resource "aws_iam_role_policy" "state_access" {
  name   = "terraform-state-access"
  role   = aws_iam_role.github_plan.id
  policy = data.aws_iam_policy_document.state_access.json
}

output "github_plan_role_arn" {
  value = aws_iam_role.github_plan.arn
}
