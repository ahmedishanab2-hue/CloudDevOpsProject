variable "name_prefix" {
  description = "Prefix used to name the Jenkins resources."
  type        = string
  default     = "cloud-devops-dev"
}

variable "vpc_id" {
  description = "ID of the VPC hosting the Jenkins server."
  type        = string
}

variable "subnet_id" {
  description = "ID of the public subnet hosting the Jenkins server."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the Jenkins server."
  type        = string
  default     = "t3.medium"
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair used for SSH access."
  type        = string
  default     = null
}

variable "allowed_ssh_cidr_blocks" {
  description = "CIDR blocks allowed to reach SSH on the Jenkins server."
  type        = list(string)
  default     = []
}

variable "allowed_jenkins_cidr_blocks" {
  description = "CIDR blocks allowed to reach the Jenkins UI on port 8080."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common tags applied to the Jenkins resources."
  type        = map(string)
  default     = {}
}
