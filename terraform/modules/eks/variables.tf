variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "name_prefix" {
  description = "Prefix used to name the EKS IAM resources."
  type        = string
  default     = "cloud-devops-dev"
}

variable "private_subnet_ids" {
  description = "IDs of at least two private subnets in different availability zones."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "At least two private subnets in different availability zones are required."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.37"
}

variable "endpoint_public_access" {
  description = "Whether the EKS control plane endpoint is publicly reachable."
  type        = bool
  default     = true
}

variable "endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach a public EKS control plane endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_ebs_csi_driver" {
  description = "Whether to install the EKS add-on required by the gp3 StorageClass."
  type        = bool
  default     = true
}

variable "node_instance_types" {
  description = "Instance types used by the managed worker nodes."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "capacity_type" {
  description = "Capacity type for the managed node group."
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.capacity_type)
    error_message = "capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "ami_type" {
  description = "AMI type for the managed node group."
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "node_disk_size" {
  description = "EBS volume size in GiB for each worker node."
  type        = number
  default     = 20
}

variable "min_size" {
  description = "Minimum number of worker nodes."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of worker nodes."
  type        = number
  default     = 4
}

variable "desired_size" {
  description = "Desired number of worker nodes."
  type        = number
  default     = 2

  validation {
    condition     = var.desired_size >= var.min_size && var.desired_size <= var.max_size
    error_message = "desired_size must be between min_size and max_size."
  }
}

variable "tags" {
  description = "Common tags applied to the EKS resources."
  type        = map(string)
  default     = {}
}
