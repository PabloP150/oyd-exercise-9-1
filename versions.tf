terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      # Pinned below 5.83 to avoid a v5.100 routing regression with aliased
      # providers + the AWS/Billing namespace (EstimatedCharges alarm).
      version = ">= 5.40, < 5.83"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Task 3: billing metrics (EstimatedCharges) are only published in us-east-1.
# This aliased provider lets us reach them no matter the default region.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
