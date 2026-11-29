variable "repository_name" {
  description = "Name of the ECR repository."
  type        = string
  default     = "cloud-devops-app"
}

variable "image_tag_mutability" {
  description = "Image tag mutability setting for the repository."
  type        = string
  default     = "MUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "scan_on_push" {
  description = "Whether images are scanned for vulnerabilities after a push."
  type        = bool
  default     = true
}

variable "encryption_type" {
  description = "Encryption type for images in the repository."
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "KMS"], var.encryption_type)
    error_message = "encryption_type must be AES256 or KMS."
  }
}

variable "kms_key_arn" {
  description = "KMS key ARN used when encryption_type is KMS."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common tags applied to the ECR resources."
  type        = map(string)
  default     = {}
}
