
terraform {
  backend "s3" {
    bucket         = "tf-state-728182301123-main"
    key            = "aws-saas-starter/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tf-locks"
    encrypt        = true
  }
}
