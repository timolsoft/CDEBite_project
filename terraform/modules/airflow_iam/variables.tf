variable "name_prefix" {
  description = "Prefix for resource names, e.g. cdebite-dev"
  type        = string
}

variable "raw_bucket_arn" {
  description = "The ARN of the raw data bucket airflow writes to"
  type        = string
}

variable "ssm_parameter_prefix" {
  description = "SSM path airflow may read sectret from e.g /cdebite/dev"
  type        = string
}

variable "redshift_secret_arn" {
  description = "Secrets Manager ARN of the redshift admin secret. null = redshift disabled"
  type        = string
  default     = null
}

variable "redshift_workgroup_arn" {
  description = "ARN of redshift severless workgroup null = redshift disabled"
  type        = string
  default     = null
}