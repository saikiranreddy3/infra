
variable "aws_region" {
  description = "AWS region where ECR repositories exist"
  type        = string
  default     = "us-east-1"
}

variable "github_owner" {
  description = "GitHub username or organization"
  type        = string
  default     = "saikiranreddy3"
}

variable "github_repositories" {
  description = "Repositories allowed to assume this role"
  type        = list(string)
  default     = ["frontend", "backend"]
}

variable "allowed_branches" {
  description = "Branches allowed to assume the role"
  type        = list(string)
  default     = ["develop", "release/*"]
}

variable "ecr_repository_names" {
  description = "ECR repositories GitHub Actions can push to"
  type        = list(string)

  default = [
    "pharma-ui",
    "api-gateway",
    "auth-service",
    "drug-catalog-service",
    "inventory-service",
    "manufacturing-service",
    "supplier-service",
    "notification-service"
  ]
}
