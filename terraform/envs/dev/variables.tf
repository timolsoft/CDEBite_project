variable "project" {
  description = "project name"
  type        = string
}

variable "environment" {
  description = "deployment environment"
  type        = string


  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be either 'dev' or 'prod'."
  }
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-2"
}


variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}
