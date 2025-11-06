terraform {
  required_version = ">= 1.9.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.80.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "= 2.5.2"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project       = var.project
      Stage         = var.stage
      ProvisionedBy = "Terraform"
      Layer         = "infrastructure"
    }
  }
}
