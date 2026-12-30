data "aws_iam_policy_document" "ec2_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name_prefix}-airflow-ec2"
  description        = "IAM role for Airflow EC2 tasks"
  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.name_prefix}-airflow-ec2"
  role = aws_iam_role.this.name
}


data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "pipeline" {

  statement {
    sid       = "listRawBucket"
    actions   = ["s3:ListBucket"]
    resources = [var.raw_bucket_arn]

  }

  statement {
    sid       = "ReadWriteObjects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:AbortMultipartUpload"]
    resources = ["${var.raw_bucket_arn}/*"]
  }



  statement {
    sid = "ReadPipelineSecrets"
    actions = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath",
    ]
    resources = ["arn:aws:ssm:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:parameter${var.ssm_parameter_prefix}/*"]
  }

  dynamic "statement" {
    for_each = var.redshift_secret_arn == null ? [] : [1]
    content {
      sid       = "ReadRedshiftSecret"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = [var.redshift_secret_arn]
    }
  }
  dynamic "statement" {
    for_each = var.redshift_workgroup_arn == null ? [] : [1]
    content {
      sid       = "RunRedshiftDataApi"
      actions   = ["redshift-data:ExecuteStatement", "redshift-data:BatchExecuteStatement", ]
      resources = [var.redshift_workgroup_arn]
    }
  }

  dynamic "statement" {
    for_each = var.redshift_workgroup_arn == null ? [] : [1]
    content {
      sid = "ReadOwnDataApiResults"
      actions = [
        "redshift-data:DescribeStatement",
        "redshift-data:GetStatementResult",
      ]
      resources = ["*"]
    }
  }

}


resource "aws_iam_policy" "pipeline" {
  name        = "${var.name_prefix}-airflow-pipeline"
  description = "Least-privilege access for the airflow pipeline:raw bucket and SSM secret"
  policy      = data.aws_iam_policy_document.pipeline.json
}

resource "aws_iam_role_policy_attachment" "pipeline" {
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.pipeline.arn
}

