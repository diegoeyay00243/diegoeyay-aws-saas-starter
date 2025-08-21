
output "cloudfront_domain_name" { value = module.cdn.cloudfront_domain_name }
output "api_url"               { value = module.api.api_invoke_url }
output "ddb_table"             { value = module.ddb.table_name }
output "site_east_bucket"      { value = module.site_east.bucket_name }
output "site_west_bucket"      { value = module.site_west.bucket_name }
