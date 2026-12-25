resource "aws_apigatewayv2_api" "lambda" {
  name          = "cloud-resume-challenge"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = local.allow_origins
    allow_methods = local.allow_methods
    allow_headers = local.allow_headers
    max_age       = local.max_age
  }
}

resource "aws_apigatewayv2_stage" "lambda" {
  api_id = aws_apigatewayv2_api.lambda.id

  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_burst_limit = 10
    throttling_rate_limit  = 5
  }

  # resume-summarizer and job-match-calculator call paid, metered AI 
  # APIs (Bedrock / OpenAI) per request, so they get a much tighter
  # ceiling than the rest of the API. This is a coarse, account-wide backstop against traffic bursts; the real per-caller cost control 
  # is the DynamoDB rate limiter inside the Lambda code itself 
  # (src/rate_limiter.py).
  route_settings {
    route_key              = "POST /resume-summarizer"
    throttling_burst_limit = 2
    throttling_rate_limit  = 1
  }

  route_settings {
    route_key              = "POST /job-match-calculator"
    throttling_burst_limit = 2
    throttling_rate_limit  = 1
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gw.arn

    format = jsonencode({
      requestId               = "$context.requestId"
      sourceIp                = "$context.identity.sourceIp"
      requestTime             = "$context.requestTime"
      protocol                = "$context.protocol"
      httpMethod              = "$context.httpMethod"
      resourcePath            = "$context.resourcePath"
      routeKey                = "$context.routeKey"
      status                  = "$context.status"
      responseLength          = "$context.responseLength"
      integrationErrorMessage = "$context.integrationErrorMessage"
      }
    )
  }
}

# API Gateway integrations
resource "aws_apigatewayv2_integration" "resume_summarizer" {
  api_id = aws_apigatewayv2_api.lambda.id

  integration_uri        = aws_lambda_function.resume_summarizer.invoke_arn
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "job_match_calculator" {
  api_id = aws_apigatewayv2_api.lambda.id

  integration_uri        = module.job_match_lambda.lambda_function_invoke_arn
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "get_visitor_counter" {
  api_id = aws_apigatewayv2_api.lambda.id

  integration_uri        = aws_lambda_function.get_visitor_counter.invoke_arn
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "post_visitor_counter_increment" {
  api_id = aws_apigatewayv2_api.lambda.id

  integration_uri        = aws_lambda_function.post_visitor_counter_increment.invoke_arn
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "post_unique_visitor_counter_increment" {
  api_id = aws_apigatewayv2_api.lambda.id

  integration_uri        = aws_lambda_function.post_unique_visitor_counter_increment.invoke_arn
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# API Gateway routes
resource "aws_apigatewayv2_route" "get_visitor_counter" {
  api_id = aws_apigatewayv2_api.lambda.id

  route_key = "GET /visitorCount"
  target    = "integrations/${aws_apigatewayv2_integration.get_visitor_counter.id}"
}

resource "aws_apigatewayv2_route" "post_visitor_counter_increment" {
  api_id = aws_apigatewayv2_api.lambda.id

  route_key = "POST /visitorCount/increment"
  target    = "integrations/${aws_apigatewayv2_integration.post_visitor_counter_increment.id}"
}

resource "aws_apigatewayv2_route" "post_unique_visitor_counter_increment" {
  api_id = aws_apigatewayv2_api.lambda.id

  route_key = "POST /uniqueVisitorCount/increment"
  target    = "integrations/${aws_apigatewayv2_integration.post_unique_visitor_counter_increment.id}"
}

resource "aws_apigatewayv2_route" "post_resume_summarizer" {
  api_id = aws_apigatewayv2_api.lambda.id

  route_key = "POST /resume-summarizer"
  target    = "integrations/${aws_apigatewayv2_integration.resume_summarizer.id}"
}

resource "aws_apigatewayv2_route" "post_job_match_calculator" {
  api_id = aws_apigatewayv2_api.lambda.id

  route_key = "POST /job-match-calculator"
  target    = "integrations/${aws_apigatewayv2_integration.job_match_calculator.id}"
}

resource "aws_cloudwatch_log_group" "api_gw" {
  name = "/aws/api_gw/${aws_apigatewayv2_api.lambda.name}"

  retention_in_days = local.retention
}