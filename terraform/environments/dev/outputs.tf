output "vpc_id" {
  value = module.networking.vpc_id
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "rds_endpoint" {
  value = module.database.endpoint
}

output "rds_master_secret_arn" {
  value = module.database.master_secret_arn
}

output "argocd_namespace" {
  value = var.enable_argocd ? module.argocd[0].namespace : null
}

output "alb_security_group_id" {
  value = module.security.alb_security_group_id
}

output "github_terraform_role_arn" {
  value = module.iam.github_terraform_role_arn
}

output "alb_security_group_id" {
  value = module.security.alb_security_group_id
}

output "github_terraform_role_arn" {
  value = module.iam.github_terraform_role_arn
}
