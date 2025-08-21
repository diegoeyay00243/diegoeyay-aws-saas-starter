
variable "primary_domain_name" { type = string }
variable "secondary_domain_name" { type = string }
variable "domain_name" { type = string, default = null }
resource "aws_cloudfront_origin_access_control" "oac" {
  name = "site-oac"
  description = "OAC for S3 origins"
  signing_behavior = "always"
  signing_protocol = "sigv4"
  origin_access_control_origin_type = "s3"
}
resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  default_root_object = "index.html"
  origin {
    domain_name              = var.primary_domain_name
    origin_id                = "primary-s3"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }
  origin {
    domain_name              = var.secondary_domain_name
    origin_id                = "secondary-s3"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }
  origin_group {
    origin_id = "group-s3"
    failover_criteria { status_codes = [403,404,500,502,503,504] }
    member { origin_id = "primary-s3" }
    member { origin_id = "secondary-s3" }
  }
  default_cache_behavior {
    target_origin_id       = "group-s3"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET","HEAD","OPTIONS"]
    cached_methods         = ["GET","HEAD"]
  }
  restrictions { geo_restriction { restriction_type = "none" } }
  viewer_certificate { cloudfront_default_certificate = true }
}
output "cloudfront_domain_name" { value = aws_cloudfront_distribution.cdn.domain_name }
