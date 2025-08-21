.PHONY: init plan apply destroy lint fmt test bootstrap

AWS_REGION ?= us-east-1
ENV ?= dev

init:
	cd infra && terraform init

plan:
	cd infra && terraform workspace select $(ENV) || terraform workspace new $(ENV)
	cd infra && TF_VAR_env=$(ENV) terraform plan -input=false

apply:
	cd infra && terraform workspace select $(ENV) || terraform workspace new $(ENV)
	cd infra && TF_VAR_env=$(ENV) terraform apply -auto-approve

destroy:
	cd infra && terraform workspace select $(ENV) || terraform workspace new $(ENV)
	cd infra && TF_VAR_env=$(ENV) terraform destroy -auto-approve

fmt:
	terraform -chdir=infra fmt -recursive

lint:
	pre-commit run -a || true

bootstrap:
	@echo "Create S3 bucket and DynamoDB table for Terraform backend (run once)."
	@echo "aws s3api create-bucket --bucket tf-state-728182301123-main --region $(AWS_REGION) --create-bucket-configuration LocationConstraint=$(AWS_REGION)"
	@echo "aws dynamodb create-table --table-name tf-locks --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST --region $(AWS_REGION)"
