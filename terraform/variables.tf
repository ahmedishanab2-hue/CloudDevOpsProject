variable "aws_region" {
  description = "AWS region used for all resources."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Optional prefix override for resource names."
  type        = string
  default     = null
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT gateway for outbound traffic from private subnets."
  type        = bool
  default     = true
}

variable "jenkins_instance_type" {
  description = "EC2 instance type for the Jenkins server."
  type        = string
  default     = "t3.medium"
}

variable "jenkins_key_pair_name" {
  description = "Name of an existing EC2 key pair used for SSH access to Jenkins."
  type        = string
  default     = null
}

variable "jenkins_allowed_ssh_cidr_blocks" {
  description = "CIDR blocks allowed to reach SSH on the Jenkins server."
  type        = list(string)
  default     = []
}

variable "jenkins_allowed_ui_cidr_blocks" {
  description = "CIDR blocks allowed to reach the Jenkins UI on port 8080."
  type        = list(string)
  default     = []
}

variable "eks_cluster_name" {
  description = "Optional EKS cluster name override."
  type        = string
  default     = null
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.37"
}

variable "eks_enable_ebs_csi_driver" {
  description = "Whether to install the EKS add-on required by the gp3 StorageClass."
  type        = bool
  default     = true
}

variable "eks_node_instance_types" {
  description = "Instance types used by the EKS worker nodes."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "eks_min_size" {
  description = "Minimum number of EKS worker nodes."
  type        = number
  default     = 2
}

variable "eks_max_size" {
  description = "Maximum number of EKS worker nodes."
  type        = number
  default     = 4
}

variable "eks_desired_size" {
  description = "Desired number of EKS worker nodes."
  type        = number
  default     = 2
}

variable "eks_endpoint_public_access" {
  description = "Whether the EKS control plane endpoint is publicly reachable."
  type        = bool
  default     = true
}

variable "eks_endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach a public EKS control plane endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ecr_repository_name" {
  description = "Name of the ECR repository."
  type        = string
  default     = "cloud-devops-app"
}

variable "ecr_image_tag_mutability" {
  description = "Image tag mutability setting for the ECR repository."
  type        = string
  default     = "MUTABLE"
}

variable "ecr_scan_on_push" {
  description = "Whether ECR scans images after a push."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags applied to all resources."
  type        = map(string)
  default     = {}
}
