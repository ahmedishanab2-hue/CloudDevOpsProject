variable "name_prefix" {
  description = "Prefix used to name the network resources."
  type        = string
  default     = "cloud-devops-dev"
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

variable "availability_zones" {
  description = "Availability zones mapped by index to the public and private subnets."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= max(length(var.public_subnet_cidrs), length(var.private_subnet_cidrs))
    error_message = "availability_zones must contain at least as many zones as the largest subnet list."
  }
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT gateway for outbound traffic from private subnets."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to all network resources."
  type        = map(string)
  default     = {}
}
