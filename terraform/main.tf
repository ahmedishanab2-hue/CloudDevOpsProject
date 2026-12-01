data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name_prefix  = var.name_prefix != null ? var.name_prefix : "cloud-devops-${var.environment}"
  cluster_name = var.eks_cluster_name != null ? var.eks_cluster_name : "${local.name_prefix}-eks"
  azs          = slice(data.aws_availability_zones.available.names, 0, 2)

  common_tags = merge({
    Project     = "CloudDevOpsProject"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }, var.tags)
}

check "two_availability_zones" {
  assert {
    condition     = length(data.aws_availability_zones.available.names) >= 2
    error_message = "The selected region must expose at least two availability zones."
  }
}

module "network" {
  source = "./modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = local.azs
  enable_nat_gateway   = var.enable_nat_gateway
  tags                 = local.common_tags
}

module "server" {
  source = "./modules/server"

  name_prefix                 = local.name_prefix
  vpc_id                      = module.network.vpc_id
  subnet_id                   = module.network.public_subnet_ids[0]
  instance_type               = var.jenkins_instance_type
  key_pair_name               = var.jenkins_key_pair_name
  allowed_ssh_cidr_blocks     = var.jenkins_allowed_ssh_cidr_blocks
  allowed_jenkins_cidr_blocks = var.jenkins_allowed_ui_cidr_blocks
  tags                        = local.common_tags
}

module "eks" {
  source = "./modules/eks"

  cluster_name                 = local.cluster_name
  name_prefix                  = local.name_prefix
  private_subnet_ids           = module.network.private_subnet_ids
  kubernetes_version           = var.kubernetes_version
  endpoint_public_access       = var.eks_endpoint_public_access
  endpoint_public_access_cidrs = var.eks_endpoint_public_access_cidrs
  enable_ebs_csi_driver        = var.eks_enable_ebs_csi_driver
  node_instance_types          = var.eks_node_instance_types
  min_size                     = var.eks_min_size
  max_size                     = var.eks_max_size
  desired_size                 = var.eks_desired_size
  tags                         = local.common_tags
}

module "ecr" {
  source = "./modules/ecr"

  repository_name      = var.ecr_repository_name
  image_tag_mutability = var.ecr_image_tag_mutability
  scan_on_push         = var.ecr_scan_on_push
  tags                 = local.common_tags
}
