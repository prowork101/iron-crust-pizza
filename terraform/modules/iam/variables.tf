variable "name" {
  type = string
}

variable "github_org" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "github_environment" {
  type = string, default = "dev"
}

variable "oidc_provider_arn" {
  type = string, description = "Existing AWS IAM GitHub OIDC provider ARN"
}
