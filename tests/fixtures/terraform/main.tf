# Clean fixture: resources configured to pass Checkov's default policies.
# Never applied; used only to prove the iac-scan template passes clean code.

terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_caller_identity" "current" {}

resource "aws_kms_key" "logs" {
  description             = "Encrypts the fixture log group"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  # Key policies require Resource "*" (it means "this key"). Defined inline so
  # IAM-policy checks meant for identity policies do not misfire on it.
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{
      Sid       = "AccountAdmin"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/fixture/app"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.logs.arn
}
