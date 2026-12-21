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

variable "noncurrent_version_expiration_days" {
  description = "Number of days after which non-current versions of objects will be permanently deleted"
  type        = number
  default     = 30
}

variable "abort_incomplete_multipart_upload_days" {
  description = "Number of days after which incomplete multipart uploads will be aborted"
  type        = number
  default     = 7
}
variable "expriation_days" {
  description = "Number of days after which objects will be permanently deleted"
  type        = number
  default     = null
}

