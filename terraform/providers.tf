terraform {
    required_version = ">= 1.5.0"

    backend "s3" {
        bucket = "bedrock-tf-state-alt-soe-025-5089"
        key    = "state/terraform.tfstate"
        region = "us-east-1"
    }

    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = "~> 5.0"
        }
    }
}    

    provider "aws" {
        region = var.aws_region

    default_tags {
        tags = {
            Project = "karatu-2025-capstone"
        }
    }
}