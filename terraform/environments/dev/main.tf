data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = "iron-crust-pizza-dev"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "networking" {
  source   = "../../modules/networking"
  name     = local.name
  vpc_cidr = var.vpc_cidr
  azs      = local.azs
}

module "eks" {
  source                               = "../../modules/eks"
  name                                 = local.name
  cluster_version                      = var.cluster_version
  vpc_id                               = module.networking.vpc_id
  subnet_ids                           = module.networking.private_subnet_ids
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  node_instance_types                  = var.node_instance_types
}

module "database" {
  source                    = "../../modules/database"
  name                      = local.name
  vpc_id                    = module.networking.vpc_id
  subnet_ids                = module.networking.database_subnet_ids
  allowed_security_group_id = module.eks.node_security_group_id
  db_instance_class         = var.db_instance_class
  db_name                   = var.db_name
  db_username               = var.db_username
}

module "ecr" {
  source = "../../modules/ecr"
  name   = "iron-crust-pizza"
}

module "argocd" {
  count         = var.enable_argocd ? 1 : 0
  source        = "../../modules/argocd"
  chart_version = var.argocd_chart_version
  depends_on    = [module.eks]
}

module "security" {
  source = "../../modules/security"
  name   = local.name
  vpc_id = module.networking.vpc_id
}

module "iam" {
  source            = "../../modules/iam"
  name              = local.name
  github_org        = var.github_org
  github_repo       = var.github_repo
  oidc_provider_arn = var.github_oidc_provider_arn
}
