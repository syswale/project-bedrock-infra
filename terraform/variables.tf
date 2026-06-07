variable "aws_region" {
    description = "AWS Region for the capstone project"
    type       = string
    default    = "us-east-1"
}

variable "vpc_cidr" {
    description = "CIDR block for the VPC"
    type        = string
    default     = "10.0.0.0/16"
}

variable "student_id_suffix" {
  description = "student ID for unique naming"
  type        = string
  default     = "alt-soe-025-5089" 
}