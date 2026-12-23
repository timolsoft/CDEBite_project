output "vpc_id" {
  description = "The ID of the dev VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "The IDs of the dev public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "The IDs of the dev private subnets"
  value       = module.vpc.private_subnet_ids
}

output "redshift_endpoint" {
  description = "Redshift Serverless endpoint (null when enable_redshift = false)"
  value       = one(module.redshift[*].endpoint)
}

output "redshift_admin_secret_arn" {
  description = "Secrets Manager ARN of the Redshift admin password"
  value       = one(module.redshift[*].admin_password_secret_arn)
}
output "airflow_instance_id" {
  description = "ID of the Airflow EC2 instance"
  value       = module.airflow_ec2.instance_id
}