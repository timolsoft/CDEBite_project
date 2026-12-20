variable "name_prefix" {
  description = "Prefix for resource names, e.g. cdebite-dev"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC, e.g. 10.0.0.0/16"
  type        = string
}

variable "public_subnets" {
  description = "maps of AZ name => CIDR block for public subnets"
  type        = map(string)
}

variable "private_subnets" {
  description = "maps of AZ name => CIDR block for private subnets"
  type        = map(string)

}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway for private subnets"
  type        = bool
  default     = false
}

