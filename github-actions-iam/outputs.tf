
output "github_actions_role_name" {
  description = "IAM role assumed by GitHub Actions"
  value       = aws_iam_role.github_actions.name
}

output "github_actions_role_arn" {
  description = "IAM role ARN for GitHub Actions"
  value       = aws_iam_role.github_actions.arn
}

output "ecr_policy_arn" {
  description = "ECR push policy ARN"
  value       = aws_iam_policy.ecr_push.arn
}
