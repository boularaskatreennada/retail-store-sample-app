provider "aws" {
  region = var.aws_region
}

data "aws_iam_role" "lab_role" {
  name = var.lab_role_name
}

data "aws_availability_zones" "available" {
  state = "available"
}