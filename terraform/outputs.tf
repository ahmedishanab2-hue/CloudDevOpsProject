output "vpc_id" {
  description = "ID of the provisioned VPC."
  value       = module.network.vpc_id
}

output "availability_zones" {
  description = "Availability zones used by the subnets."
  value       = local.azs
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.network.private_subnet_ids
}

output "nat_gateway_ids" {
  description = "IDs of the NAT gateways."
  value       = module.network.nat_gateway_ids
}

output "network_acl_id" {
  description = "ID of the network ACL."
  value       = module.network.network_acl_id
}

output "jenkins_instance_id" {
  description = "ID of the Jenkins EC2 instance."
  value       = module.server.instance_id
}

output "jenkins_public_ip" {
  description = "Public IP address of the Jenkins EC2 instance."
  value       = module.server.public_ip
}

output "jenkins_security_group_id" {
  description = "ID of the Jenkins security group."
  value       = module.server.security_group_id
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Control plane endpoint of the EKS cluster."
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_certificate_authority_data" {
  description = "Base64 encoded certificate authority data for the EKS cluster."
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "eks_node_group_id" {
  description = "ID of the managed worker node group."
  value       = module.eks.node_group_id
}

output "eks_node_iam_role_arn" {
  description = "ARN of the IAM role used by the EKS worker nodes."
  value       = module.eks.node_iam_role_arn
}

output "eks_oidc_issuer" {
  description = "OIDC issuer URL used to configure IRSA for cluster add-ons."
  value       = module.eks.oidc_issuer
}

output "eks_ebs_csi_driver_addon_id" {
  description = "ID of the EBS CSI driver EKS add-on."
  value       = module.eks.ebs_csi_driver_addon_id
}

output "ecr_repository_url" {
  description = "URL of the ECR repository."
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the ECR repository."
  value       = module.ecr.repository_arn
}
