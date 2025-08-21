
variable "source_bucket" { type = string }
variable "destination_bucket_arn" { type = string }
variable "destination_bucket_account_id" { type = string }
data "aws_iam_policy_document" "assume" {
  statement { actions = ["sts:AssumeRole"]
    principals { type = "Service"; identifiers = ["s3.amazonaws.com"] } }
}
resource "aws_iam_role" "replication" {
  name               = "s3-replication-${replace(var.source_bucket, ".", "-")}"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}
data "aws_iam_policy_document" "replication" {
  statement {
    actions = ["s3:GetReplicationConfiguration","s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.source_bucket}"]
  }
  statement {
    actions = ["s3:GetObjectVersion","s3:GetObjectVersionAcl","s3:GetObjectVersionForReplication",
               "s3:GetObjectVersionTagging","s3:ObjectOwnerOverrideToBucketOwner",
               "s3:ReplicateObject","s3:ReplicateDelete","s3:ReplicateTags"]
    resources = ["arn:aws:s3:::${var.source_bucket}/*"]
  }
  statement {
    actions = ["s3:ReplicateObject","s3:ReplicateDelete","s3:ReplicateTags","s3:ObjectOwnerOverrideToBucketOwner"]
    resources = ["${var.destination_bucket_arn}/*"]
  }
}
resource "aws_iam_role_policy" "replication" {
  role   = aws_iam_role.replication.id
  policy = data.aws_iam_policy_document.replication.json
}
resource "aws_s3_bucket_replication_configuration" "replication" {
  role   = aws_iam_role.replication.arn
  bucket = var.source_bucket
  rule {
    id     = "replicate-all"
    status = "Enabled"
    delete_marker_replication { status = "Enabled" }
    filter {}
    destination {
      bucket        = var.destination_bucket_arn
      account       = var.destination_bucket_account_id
      storage_class = "STANDARD"
      metrics { status = "Disabled" }
      replication_time { status = "Disabled" }
    }
  }
}
