#dev

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "terraform_state-dev" {
  bucket = "url-shortener-terraform-state-dev-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "terraform-state-dev"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state-dev" {
  bucket = aws_s3_bucket.terraform_state-dev.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state-dev" {
  bucket = aws_s3_bucket.terraform_state-dev.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state-dev" {
  bucket = aws_s3_bucket.terraform_state-dev.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


#prod


resource "aws_s3_bucket" "terraform_state-prod" {
  bucket = "url-shortener-terraform-state-prod-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "terraform-state-prod"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state-prod" {
  bucket = aws_s3_bucket.terraform_state-prod.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state-prod" {
  bucket = aws_s3_bucket.terraform_state-prod.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state-prod" {
  bucket = aws_s3_bucket.terraform_state-prod.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}