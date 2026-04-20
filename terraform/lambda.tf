resource "aws_lambda_function" "app" {
  function_name = "${var.your_name}-lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"

  s3_bucket = aws_s3_bucket.lambda_versions.id
  s3_key    = "placeholder.zip" # Will be updated by CI/CD

  vpc_config {
    subnet_ids         = module.vpc.private_subnets
    security_group_ids = [aws_security_group.app_sg.id]
  }

  environment {
    variables = {
      PLATFORM = "LAMBDA"
    }
  }

  lifecycle {
    ignore_changes = [s3_key]
  }
}

resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.app.function_name
  principal     = "apigateway.amazonaws.com"
}
