
variable "bucket_name" { type = string }
resource "aws_s3_bucket" "this" { bucket = var.bucket_name }
resource "aws_s3_bucket_versioning" "v" { bucket = aws_s3_bucket.this.id
  versioning_configuration { status = "Enabled" } }
resource "aws_s3_bucket_server_side_encryption_configuration" "sse" {
  bucket = aws_s3_bucket.this.bucket
  rule { apply_server_side_encryption_by_default { sse_algorithm = "AES256" } }
}
output "bucket_name" { value = aws_s3_bucket.this.bucket }
