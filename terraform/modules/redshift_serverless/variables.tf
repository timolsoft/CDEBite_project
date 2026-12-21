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

