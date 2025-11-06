terraform {
  required_version = ">= 1.9.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.80.0"
    }
  }
  # backend "s3" {
  #   bucket = "faas-basic-web-api-test-tf-state"
  #   key    = "dev/service.tfstate"
  #   region = "ap-northeast-1"
  # }
}