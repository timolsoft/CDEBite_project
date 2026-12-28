data "aws_iam_policy_document" "copy_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["redshift.amazonaws.com", "redshift-serverless.amazonaws.com", ]
    }
  }
}

resource "aws_iam_role" "copy" {
  name               = "${var.name_prefix}-redshift-copy"
  description        = "Assumed by Redshift to COPY data from the raw bucket (read-only)"
  assume_role_policy = data.aws_iam_policy_document.copy_trust.json
}

data "aws_iam_policy_document" "copy_read_raw" {
  statement {
    sid       = "ListRawBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [var.raw_bucket_arn]
  }
  statement {

    sid       = "ReadRawObjects"
    actions   = ["s3:GetObject"]
    resources = ["${var.raw_bucket_arn}/*"]
  }
}
resource "aws_iam_role_policy" "copy_read_raw" {
  name   = "read-raw-bucket"
  role   = aws_iam_role.copy.id
  policy = data.aws_iam_policy_document.copy_read_raw.json
}


# ---------- Network access ----------
resource "aws_security_group" "redshift" {
  name        = "${var.name_prefix}-redshift-sg"
  description = "Redshift Serverless: inbound 5439 from allowed SGs only"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-redshift-sg"
  }
}

# One inbound rule per allowed security group (today: just Airflow)
resource "aws_vpc_security_group_ingress_rule" "from_allowed" {
  for_each = toset(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.redshift.id
  description                  = "Redshift from allowed security group"
  ip_protocol                  = "tcp"
  from_port                    = 5439
  to_port                      = 5439
  referenced_security_group_id = each.value
}

# Outbound: reach is limited by private routing (VPC + S3 endpoint only)
resource "aws_vpc_security_group_egress_rule" "all_outbound" {
  security_group_id = aws_security_group.redshift.id
  description       = "Outbound, limited by private routing to VPC and S3 endpoint"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------- Storage side: databases, users, attached roles ----------
resource "aws_redshiftserverless_namespace" "this" {
  namespace_name        = "${var.name_prefix}-ns"
  db_name               = var.db_name
  admin_username        = var.admin_username
  manage_admin_password = true # AWS generates the password and stores it in Secrets Manager

  iam_roles            = [aws_iam_role.copy.arn]
  default_iam_role_arn = aws_iam_role.copy.arn # COPY can use IAM_ROLE default
}

# ---------- Compute side: the query engine ----------
resource "aws_redshiftserverless_workgroup" "this" {
  workgroup_name = "${var.name_prefix}-wg"
  namespace_name = aws_redshiftserverless_namespace.this.namespace_name
  base_capacity  = var.base_capacity

  subnet_ids           = var.subnet_ids
  security_group_ids   = [aws_security_group.redshift.id]
  publicly_accessible  = false # never reachable from the internet
  enhanced_vpc_routing = true  # COPY traffic stays in the VPC (via the S3 endpoint)
}


resource "aws_redshiftserverless_usage_limit" "weekly" {
  resource_arn  = aws_redshiftserverless_workgroup.this.arn
  usage_type    = "serverless-compute"
  amount        = var.max_rpu_hours_per_week
  period        = "weekly"
  breach_action = "deactivate" # turn queries OFF, not just log a warning
}


