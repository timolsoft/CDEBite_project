variable "name_prefix" {
  description = "prefix for resouce names"
  type        = string
}

variable "raw_bucket_arn" {
  description = "ARN of the raw bucket Redshift COPY reads from"
  type        = string

  validation {
    condition     = startswith(var.raw_bucket_arn, "arn:aws:s3:::")
    error_message = "raw_bucket_arn must be an s3 bucket ARN (arn:aws:s3:::)."
  }
}


variable "vpc_id" {
  description = "VPC to place the Redshift security group in"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the workgroup (3 AZs required with EVR)"
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect on port 5439 (e.g. Airflow)"
  type        = list(string)
}

variable "base_capacity" {
  description = "Base RPUs for the workgroup (4 is the smallest, where supported)"
  type        = number
  default     = 8
}

variable "max_rpu_hours_per_week" {
  description = "Cost cap: RPU-hours per week before queries are turned off"
  type        = number
  default     = 10
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "analytics"
}

variable "admin_username" {
  description = "Admin user name (password is managed by AWS Secrets Manager)"
  type        = string
  default     = "dbadmin"
}
