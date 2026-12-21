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

variable "public_subnets" {
  description = "Map of AZ name => CIDR block for public subnets"
  type        = map(string)
}

variable "private_subnets" {
  description = "Map of AZ name => CIDR block for private subnets"
  type        = map(string)
}

variable "enable_nat_gateway" {
  description = "Create a NAT Gateway so private subnets can reach the internet (incurs hourly cost)"
  type        = bool
  default     = false
}

variable "enable_redshift" {
  description = "create the redshift serverless warehouse (incur cost while active)"
  type        = bool
  default     = false
}
