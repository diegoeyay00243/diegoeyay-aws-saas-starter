
locals { name = "aws-saas-starter-${var.env}" }

module "artifacts" {
  source      = "./modules/artifact_bucket"
  bucket_name = "${local.name}-artifacts"
}

module "ddb" {
  source     = "./modules/dynamodb"
  table_name = "${local.name}-items"
}

module "api" {
  source                   = "./modules/api_gw_lambda"
  name_prefix              = local.name
  lambda_s3_bucket         = module.artifacts.bucket_name
  lambda_s3_key            = "lambdas/api/${var.release_sha}.zip"
  environment              = { TABLE_NAME = module.ddb.table_name }
  dynamodb_table_arn       = module.ddb.table_arn
}

module "worker" {
  source           = "./modules/sqs_worker"
  name_prefix      = local.name
  lambda_s3_bucket = module.artifacts.bucket_name
  lambda_s3_key    = "lambdas/worker/${var.release_sha}.zip"
}

module "site_east" {
  source      = "./modules/site_bucket"
  bucket_name = "${local.name}-site-east"
}

module "site_west" {
  source      = "./modules/site_bucket"
  providers   = { aws = aws.west }
  bucket_name = "${local.name}-site-west"
}

data "aws_caller_identity" "current" {}

module "replication" {
  source                         = "./modules/s3_replication"
  source_bucket                  = module.site_east.bucket_name
  destination_bucket_arn         = module.site_west.bucket_arn
  destination_bucket_account_id  = data.aws_caller_identity.current.account_id
}

module "cdn" {
  source                = "./modules/cloudfront_multi_origin"
  primary_domain_name   = module.site_east.regional_domain_name
  secondary_domain_name = module.site_west.regional_domain_name
  domain_name           = var.site_domain
}

module "auth" { source = "./modules/cognito", name_prefix = local.name }
module "obs"  { source = "./modules/observability", name_prefix = local.name }
