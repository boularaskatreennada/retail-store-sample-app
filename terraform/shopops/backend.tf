terraform {
  backend "s3" {
    bucket         = "shopops-tfstate-006407167039"
    key            = "shopops/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "shopops-tflock"
    encrypt        = true
  }
}
