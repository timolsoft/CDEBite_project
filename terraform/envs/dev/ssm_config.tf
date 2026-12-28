locals {
  pipeline_config_all = {
    raw_bucket          = module.raw_bucket.bucket_id
    redshift_workgroup  = one(module.redshift[*].workgroup_name)
    redshift_database   = one(module.redshift[*].db_name)
    redshift_secret_arn = one(module.redshift[*].admin_password_secret_arn)
  }

  pipeline_config = { for k, v in local.pipeline_config_all : k => v if v != null }
}
resource "aws_ssm_parameter" "pipeline_config" {
  for_each = local.pipeline_config

  name  = "/${lower(var.project)}/${var.environment}/config/${each.key}"
  type  = "String"
  value = each.value
}