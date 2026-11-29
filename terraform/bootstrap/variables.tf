variable "region" {
  description = "AWS region for the Terraform state backend resources."
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Globally unique name of the S3 bucket storing Terraform state."
  type        = string
  default     = "cloud-devopsproject-terraform-state"
}

variable "lock_table_name" {
  description = "Name of the DynamoDB table used for state locking."
  type        = string
  default     = "cloud-devopsproject-terraform-locks"
}

variable "tags" {
  description = "Common tags applied to the backend resources."
  type        = map(string)
  default = {
    Project   = "CloudDevOpsProject"
    ManagedBy = "Terraform"
    Purpose   = "terraform-state"
  }
}
