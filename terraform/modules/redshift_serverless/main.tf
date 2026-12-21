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

