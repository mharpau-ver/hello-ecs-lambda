resource "aws_apigatewayv2_api" "main" {
  name          = "${var.your_name}-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.main.id
  name        = "$default"
  auto_deploy = true
}

# VPC Link for ALB
resource "aws_apigatewayv2_vpc_link" "alb" {
  name               = "${var.your_name}-vpc-link"
  security_group_ids = [aws_security_group.app_sg.id]
  subnet_ids         = module.vpc.private_subnets
}

# Integrations
resource "aws_apigatewayv2_integration" "lambda" {
  api_id             = aws_apigatewayv2_api.main.id
  integration_type   = "AWS_PROXY"
  integration_method = "POST"
  integration_uri    = aws_lambda_function.app.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "ecs" {
  api_id             = aws_apigatewayv2_api.main.id
  integration_type   = "HTTP_PROXY"
  integration_method = "ANY"
  integration_uri    = aws_lb_listener.ecs.arn
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.alb.id
}

# Routes
resource "aws_apigatewayv2_route" "lambda" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "GET /"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_route" "ecs" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "ANY /ecs"
  target    = "integrations/${aws_apigatewayv2_integration.ecs.id}"
}

resource "aws_apigatewayv2_route" "ecs_any" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "ANY /ecs/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.ecs.id}"
}
