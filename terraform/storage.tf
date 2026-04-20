resource "aws_ecr_repository" "app" {
  name                 = "${var.your_name}-app"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_s3_bucket" "lambda_versions" {
  bucket = "${var.your_name}-lambda-versions-${var.region}"
}

resource "aws_s3_bucket_acl" "lambda_versions_acl" {
  bucket = aws_s3_bucket.lambda_versions.id
  acl    = "private"
}
