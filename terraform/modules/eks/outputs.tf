output "cluster_id" {
  description = "ID of the EKS cluster."
  value       = aws_eks_cluster.this.id
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "Control plane endpoint of the EKS cluster."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate authority data for the EKS cluster."
  value       = aws_eks_cluster.this.certificate_authority[0].data
  sensitive   = true
}

output "cluster_security_group_id" {
  description = "ID of the security group created for the EKS control plane."
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

output "cluster_iam_role_arn" {
  description = "ARN of the IAM role used by the EKS control plane."
  value       = aws_iam_role.cluster.arn
}

output "node_group_id" {
  description = "ID of the managed worker node group."
  value       = aws_eks_node_group.workers.id
}

output "node_group_status" {
  description = "Status of the managed worker node group."
  value       = aws_eks_node_group.workers.status
}

output "node_iam_role_arn" {
  description = "ARN of the IAM role used by the worker nodes."
  value       = aws_iam_role.node.arn
}

output "oidc_issuer" {
  description = "OIDC issuer URL used to configure IRSA for cluster add-ons."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "ebs_csi_driver_addon_id" {
  description = "ID of the EBS CSI driver EKS add-on."
  value       = try(aws_eks_addon.ebs_csi_driver[0].id, null)
}
