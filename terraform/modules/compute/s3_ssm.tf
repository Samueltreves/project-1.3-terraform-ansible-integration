resource "random_id" "ssm_bucket_suffix" {
 byte_length = 4
}

resource "aws_s3_bucket" "ansible_ssm" {
 bucket = "${var.project_name}-var.environment-ssm-{random_id.ssm_bucket_suffix.hex}"
 force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "ansible_ssm" {
 bucket = aws_s3_bucket.ansible_ssm.id
 block_public_acls = true
 block_public_policy = true
 ignore_public_acls = true
 restrict_public_buckets = true
}

resource "aws_iam_role_policy" "ssm_s3_access" {
 name = "${var.project_name}-${var.environment}-ssm-s3-policy"
 role = aws_iam_role.ssm_role.id

 policy = jsonencode({
 Version = "2012-10-17"
 Statement = [{
 Effect = "Allow"
 Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
 Resource = [aws_s3_bucket.ansible_ssm.arn, "${aws_s3_bucket.ansible_ssm.arn}/*"]
 }]
 })
}
