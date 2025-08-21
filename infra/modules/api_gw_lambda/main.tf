
variable "name_prefix"          { type = string }
variable "lambda_s3_bucket"     { type = string }
variable "lambda_s3_key"        { type = string }
variable "environment"          { type = map(string) }
variable "dynamodb_table_arn"   { type = string }

data "aws_iam_policy_document" "assume" {
  statement { effect = "Allow"
    principals { type = "Service"; identifiers = ["lambda.amazonaws.com"] }
    actions = ["sts:AssumeRole"]
  }
}
resource "aws_iam_role" "lambda" {
  name               = "${var.name_prefix}-api-lambda-role"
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
    actions  = ["dynamodb:GetItem","dynamodb:PutItem","dynamodb:Query","dynamodb:UpdateItem"]
    resources = [var.dynamodb_table_arn]
  }
}
resource "aws_iam_role_policy" "inline" {
  name   = "${var.name_prefix}-api-lambda-policy"
  role   = aws_iam_role.lambda.id
  policy = data.aws_iam_policy_document.policy.json
}
resource "aws_lambda_function" "api" {
  function_name    = "${var.name_prefix}-api"
  role             = aws_iam_role.lambda.arn
  handler          = "index.handler"
  runtime          = "nodejs20.x"
  s3_bucket        = var.lambda_s3_bucket
  s3_key           = var.lambda_s3_key
  environment { variables = var.environment }
}
resource "aws_apigatewayv2_api" "http" {
  name = "${var.name_prefix}-http"
  protocol_type = "HTTP"
}
resource "aws_lambda_permission" "invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http.execution_arn}/*/*"
}
resource "aws_apigatewayv2_integration" "lambda" {
  api_id = aws_apigatewayv2_api.http.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.api.arn
  payload_format_version = "2.0"
}
resource "aws_apigatewayv2_route" "get_items" {
  api_id    = aws_apigatewayv2_api.http.id
  route_key = "GET /items/{id}"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}
resource "aws_apigatewayv2_route" "post_items" {
  api_id    = aws_apigatewayv2_api.http.id
  route_key = "POST /items"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}
resource "aws_apigatewayv2_stage" "prod" {
  api_id = aws_apigatewayv2_api.http.id
  name        = "$default"
  auto_deploy = true
}
output "api_invoke_url" { value = aws_apigatewayv2_api.http.api_endpoint }
