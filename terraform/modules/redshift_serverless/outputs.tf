output "copy_role_arn" {
  description = "ARN of the role redshift uses for copy from s3"
  value       = aws_iam_role.copy.arn
}

