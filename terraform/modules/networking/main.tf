module "vpc" {
  source                       = "terraform-aws-modules/vpc/aws"
  version                      = "~> 5.0"
  name                         = var.name
  cidr                         = var.vpc_cidr
  azs                          = var.azs
  public_subnets               = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnets              = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, i + 10)]
  database_subnets             = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, i + 20)]
  create_database_subnet_group = true
  enable_nat_gateway           = true
  single_nat_gateway           = true
  enable_dns_hostnames         = true
  enable_dns_support           = true
  public_subnet_tags           = {
    "kubernetes.io/role/elb" = "1"
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
}
