variable "name_prefix" { type = string }
resource "aws_cognito_user_pool" "up" { name = "${var.name_prefix}-users" }
resource "aws_cognito_user_pool_client" "client" { name = "${var.name_prefix}-web" user_pool_id = aws_cognito_user_pool.up.id generate_secret = false explicit_auth_flows = ["ALLOW_USER_PASSWORD_AUTH","ALLOW_REFRESH_TOKEN_AUTH"] }
