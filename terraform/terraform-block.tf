# terraform block

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.69.1"
    }
  }

  required_version = "~> 1.16.3"

  backend "s3" {}
}

provider "aws" {
  region = "us-east-1"
}