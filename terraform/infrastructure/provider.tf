terraform {
  required_version = ">= 1.9.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.80.0"
    }
  }
  backend "s3" {
   bucket = "faas-g25k77-remote-state"
   key    = "dev/infrastructure.tfstate"
   region = "ap-northeast-1"
 }
}
