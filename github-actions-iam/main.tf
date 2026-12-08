

locals {
  github_subjects = flatten([
    for repo in var.github_repositories : [
      for branch in var.allowed_branches :
      "repo:${var.github_owner}/${repo}:ref:refs/heads/${branch}"
    ]
  ])

  ecr_repository_arns = [
    for repo in var.ecr_repository_names :
    "arn:${data.aws_partition.current.partition}:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${repo}"
  ]
}

# GitHub Actions trust policy
data "aws_iam_policy_document" "github_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"

      identifiers = [
        "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.github_subjects
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name                 = "pharma-dev-github-actions-role"
  assume_role_policy   = data.aws_iam_policy_document.github_assume_role.json
  max_session_duration = 3600

  tags = {
    Name        = "pharma-dev-github-actions-role"
    Environment = "dev"
    ManagedBy   = "Terraform"
    Purpose     = "GitHub Actions ECR deployment"
  }
}

# Permissions required to authenticate and push images to ECR
data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid       = "ECRAuthentication"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "ECRPushPull"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart"
    ]

    resources = local.ecr_repository_arns
  }
}

resource "aws_iam_policy" "ecr_push" {
  name        = "pharma-dev-github-actions-ecr-push"
  description = "Allow GitHub Actions to push application images to approved ECR repositories"
  policy      = data.aws_iam_policy_document.ecr_push.json
}

resource "aws_iam_role_policy_attachment" "ecr_push" {
  role       = aws_iam_role.github_actions.name
  policy_arn = aws_iam_policy.ecr_push.arn
}
