
variable "name_prefix"      { type = string }
variable "lambda_s3_bucket" { type = string }
variable "lambda_s3_key"    { type = string }
resource "aws_sqs_queue" "q" {
  name = "${var.name_prefix}-q"
  message_retention_seconds = 86400
}
data "aws_iam_policy_document" "assume" {
  statement { effect = "Allow"
    principals { type = "Service"; identifiers = ["lambda.amazonaws.com"] }
    actions = ["sts:AssumeRole"]
  }
}
resource "aws_iam_role" "lambda" {
  name               = "${var.name_prefix}-worker-role"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}
data "aws_iam_policy_document" "policy" {
  statement {
    effect = "Allow"
    actions = ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"]
    resources = ["*"]
  }
  statement {
    effect = "Allow"
    actions = ["sqs:ReceiveMessage","sqs:DeleteMessage","sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.q.arn]
  }
}
resource "aws_iam_role_policy" "inline" {
  name   = "${var.name_prefix}-worker-policy"
  role   = aws_iam_role.lambda.id
  policy = data.aws_iam_policy_document.policy.json
}
resource "aws_lambda_function" "worker" {
  function_name = "${var.name_prefix}-worker"
  role = aws_iam_role.lambda.arn
  handler = "index.handler"
  runtime = "nodejs20.x"
  s3_bucket = var.lambda_s3_bucket
  s3_key    = var.lambda_s3_key
  environment { variables = { QUEUE_URL = aws_sqs_queue.q.id } }
}
resource "aws_lambda_event_source_mapping" "trigger" {
  event_source_arn = aws_sqs_queue.q.arn
  function_name    = aws_lambda_function.worker.arn
  batch_size       = 10
}
