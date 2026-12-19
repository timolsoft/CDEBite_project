variable "name_prefix" {
  description = "Prefix for resource names, e.g. cdebite-dev"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC, e.g. 10.0.0.0/16"
  type        = string
}
