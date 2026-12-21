variable "bucket_name" {
  description = "The name of the S3 bucket"
  type        = string
}

variable "versioning_enabled" {
  description = "Whether versioning is enabled for the S3 bucket"
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Whether to force destroy the S3 bucket (delete all objects)"
  type        = bool
  default     = false
}
