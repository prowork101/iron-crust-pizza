data "aws_caller_identity" "current" {
}

resource "aws_iam_role" "github_terraform" {
  name = "${var.name}-github-terraform"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Federated = var.oidc_provider_arn }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = { StringEquals = {
        "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:environment:${var.github_environment}"
      } }
    }]
  })
}

# Intentionally no administrator or broad deployment policy attachment.
# An AWS administrator must attach a reviewed least-privilege Terraform execution policy.
