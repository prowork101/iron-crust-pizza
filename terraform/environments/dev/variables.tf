variable "aws_region" {
  type = string
}

variable "vpc_cidr" {
  type = string, default = "10.30.0.0/16"
}

variable "cluster_version" {
  type = string, default = "1.33"
}

variable "node_instance_types" {
  type = list(string), default = ["t3.large"]
}

variable "db_instance_class" {
  type = string, default = "db.t4g.micro"
}

variable "db_name" {
  type = string, default = "ironcrust"
}

variable "db_username" {
  type = string, default = "ironcrust_admin"
}

variable "enable_argocd" {
  type = bool, default = false
}

variable "argocd_chart_version" {
  type = string, default = "7.8.26"
}

variable "cluster_endpoint_public_access_cidrs" {
  type        = list(string)
  description = "Approved IPv4 CIDRs for public Kubernetes API access. Replace example before apply."
  validation {
    condition     = length(var.cluster_endpoint_public_access_cidrs) > 0 && !contains(var.cluster_endpoint_public_access_cidrs, "0.0.0.0/0")
    error_message = "Specify restricted public API access CIDRs, never 0.0.0.0/0."
  }
}

variable "github_org" {
  type = string
}

variable "github_repo" {
  type = string, default = "iron-crust-pizza"
}

variable "github_oidc_provider_arn" {
  type = string
}
