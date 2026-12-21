project     = "CDEBite"
environment = "dev"
aws_region  = "eu-west-2"
vpc_cidr    = "10.0.0.0/16"
public_subnets = {
  "eu-west-2a" = "10.0.1.0/24"
  "eu-west-2b" = "10.0.2.0/24"
}

private_subnets = {
  "eu-west-2a" = "10.0.11.0/24"
  "eu-west-2b" = "10.0.12.0/24"
  "eu-west-2c" = "10.0.13.0/24"
}
enable_nat_gateway = false

enable_redshift = true