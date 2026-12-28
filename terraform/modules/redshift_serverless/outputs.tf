output "copy_role_arn" {
  description = "ARN of the role redshift uses for copy from s3"
  value       = aws_iam_role.copy.arn
}


output "endpoint" {
  description = "Hostname Airflow and dbt connect to"
  value       = aws_redshiftserverless_workgroup.this.endpoint[0].address
}

output "port" {
  description = "Redshift port"
  value       = aws_redshiftserverless_workgroup.this.endpoint[0].port
}

output "db_name" {
  description = "Initial database name"
  value       = aws_redshiftserverless_namespace.this.db_name
}

output "admin_password_secret_arn" {
  description = "Secrets Manager ARN holding the admin password"
  value       = aws_redshiftserverless_namespace.this.admin_password_secret_arn
}

output "workgroup_arn" {
  description = "ARN of the redshift serverless workgroup (for Data API Permission)"
  value       = aws_redshiftserverless_workgroup.this.arn
}

output "workgroup_name" {
  description = "name of redshift serverless workgroup (for the data API)"
  value       = aws_redshiftserverless_workgroup.this.workgroup_name
}