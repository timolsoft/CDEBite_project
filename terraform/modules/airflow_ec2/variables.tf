variable "name_prefix" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t4g.medium"
}

variable "subnet_id" {
  description = "Public subnet to launch the Airflow instance in"
  type        = string
}

variable "vpc_security_group_ids" {
  type = list(string)
}
variable "iam_instance_profile" {
  type = string
}
variable "root_volume_size_gb" {
  type    = number
  default = 30
}