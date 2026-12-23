module "vpc" {
  source             = "../../modules/vpc"
  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  enable_nat_gateway = var.enable_nat_gateway
}

data "aws_caller_identity" "current" {}

module "raw_bucket" {
  source        = "../../modules/s3_bucket"
  bucket_name   = "${local.name_prefix}-raw-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

module "airflow_iam" {
  source                 = "../../modules/airflow_iam"
  name_prefix            = local.name_prefix
  raw_bucket_arn         = module.raw_bucket.bucket_arn
  ssm_parameter_prefix   = "/${lower(var.project)}/${var.environment}"
  redshift_secret_arn    = one(module.redshift[*].admin_password_secret_arn)
  redshift_workgroup_arn = one(module.redshift[*].workgroup_arn)
}

module "redshift" {
  count  = var.enable_redshift ? 1 : 0
  source = "../../modules/redshift_serverless"

  name_prefix                = local.name_prefix
  raw_bucket_arn             = module.raw_bucket.bucket_arn
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [aws_security_group.airflow.id]
  base_capacity              = 4 # smallest size; change to 8 if London rejects 4
}

module "airflow_ec2" {
  source                 = "../../modules/airflow_ec2"
  name_prefix            = local.name_prefix
  subnet_id              = module.vpc.public_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.airflow.id]
  iam_instance_profile   = module.airflow_iam.instance_profile_name
}