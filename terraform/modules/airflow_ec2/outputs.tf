output "instance_id" {
  description = "ID of the Airflow EC2 instance (used for SSM login and stop/start)"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Private IP of the Airflow instance inside the VPC"
  value       = aws_instance.this.private_ip
}