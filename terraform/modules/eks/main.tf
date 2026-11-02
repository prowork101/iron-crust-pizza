module "eks" {
  source                                   = "terraform-aws-modules/eks/aws"
  version                                  = "~> 20.0"
  cluster_name                             = var.name
  cluster_version                          = var.cluster_version
  cluster_endpoint_public_access           = true
  cluster_endpoint_public_access_cidrs     = var.cluster_endpoint_public_access_cidrs
  cluster_endpoint_private_access          = true
  enable_cluster_creator_admin_permissions = true
  cluster_addons                           = {
    coredns = {
    }
    kube-proxy = {
    }
    vpc-cni = {
    }
  }
  vpc_id                  = var.vpc_id
  subnet_ids              = var.subnet_ids
  eks_managed_node_groups = {
    application = {
      instance_types = var.node_instance_types
      min_size       = 3
      max_size       = 4
      desired_size   = 3
      capacity_type  = "ON_DEMAND"
      disk_size      = 40
    }
  }
  enable_irsa = true
}
