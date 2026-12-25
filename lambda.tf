module "job_match_lambda" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "~> 7.0"

  function_name = "job-match-calculator"
  handler       = "job_match_calculator.lambda_handler"
  runtime       = local.runtime
  architectures = ["x86_64"]
  timeout       = local.timeout

  source_path = [
    {
      path             = "${path.module}/src" # folder containing job_match_calculator.py
      pip_requirements = "${path.module}/src/requirements.txt"
    }
  ]

  # Build inside a Lambda-compatible Docker image so compiled wheels
  # (pydantic-core etc., used by openai) match the Lambda runtime,
  # regardless of what OS/CPU you're developing on.
  build_in_docker = true

  environment_variables = {
    OPENAI_API_KEY   = var.openai_api_key
    RATE_LIMIT_TABLE = aws_dynamodb_table.this["rate_limiter"].name
  }

  # Every call here costs OpenAI $, so the Lambda-size per-IP rate 
  # limiter (src/rate_limiter.py) needs write access to the shared
  # rate-limiter table.
  attach_policy_statements = true
  policy_statements = {
    rate_limiter_dynamodb = {
      effect    = "Allow"
      actions   = ["dynamodb:UpdateItem"]
      resources = [aws_dynamodb_table.this["rate_limiter"].arn]
    }
  }
}

resource "aws_lambda_function" "resume_summarizer" {
  function_name = "resume-summarizer"

  s3_bucket = aws_s3_bucket.lambda_bucket.id
  s3_key    = aws_s3_object.resume_summarizer.key

  runtime = local.runtime
  handler = "resume_summarizer.lambda_handler"

  source_code_hash = data.archive_file.resume_summarizer.output_base64sha256

  role    = aws_iam_role.lambda_exec.arn
  timeout = local.timeout

  environment {
    variables = {
      RATE_LIMIT_TABLE = aws_dynamodb_table.this["rate_limiter"].name
    }
  }
}

resource "aws_cloudwatch_log_group" "resume_summarizer" {
  name = "/aws/lambda/${aws_lambda_function.resume_summarizer.function_name}"

  retention_in_days = local.retention
}

resource "aws_lambda_function" "get_visitor_counter" {
  function_name = "get_visitor_counter"

  s3_bucket = aws_s3_bucket.lambda_bucket.id
  s3_key    = aws_s3_object.get_visitor_counter.key

  runtime = local.runtime
  handler = "get_visitor_counter.lambda_handler"

  source_code_hash = data.archive_file.get_visitor_counter.output_base64sha256

  role    = aws_iam_role.lambda_get_role.arn
  timeout = local.timeout
}

resource "aws_cloudwatch_log_group" "get_visitor_counter" {
  name = "/aws/lambda/${aws_lambda_function.get_visitor_counter.function_name}"

  retention_in_days = local.retention
}

resource "aws_lambda_function" "post_visitor_counter_increment" {
  function_name = "post_visitor_counter_increment"

  s3_bucket = aws_s3_bucket.lambda_bucket.id
  s3_key    = aws_s3_object.post_visitor_counter_increment.key

  runtime = local.runtime
  handler = "post_visitor_counter_increment.lambda_handler"

  source_code_hash = data.archive_file.post_visitor_counter_increment.output_base64sha256

  role    = aws_iam_role.lambda_post_role.arn
  timeout = local.timeout
}

resource "aws_cloudwatch_log_group" "post_visitor_counter_increment" {
  name = "/aws/lambda/${aws_lambda_function.post_visitor_counter_increment.function_name}"

  retention_in_days = local.retention
}

resource "aws_lambda_function" "post_unique_visitor_counter_increment" {
  function_name = "post_unique_visitor_counter_increment"

  s3_bucket = aws_s3_bucket.lambda_bucket.id
  s3_key    = aws_s3_object.post_unique_visitor_counter_increment.key

  runtime = local.runtime
  handler = "post_unique_visitor_counter_increment.lambda_handler"

  source_code_hash = data.archive_file.post_unique_visitor_counter_increment.output_base64sha256

  role    = aws_iam_role.lambda_exec.arn
  timeout = local.timeout
}

resource "aws_cloudwatch_log_group" "post_unique_visitor_counter_increment" {
  name = "/aws/lambda/${aws_lambda_function.post_unique_visitor_counter_increment.function_name}"

  retention_in_days = local.retention
}

resource "aws_lambda_permission" "api_gw_resume_summarizer" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.resume_summarizer.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.lambda.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_gw_job_match_calculator" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = module.job_match_lambda.lambda_function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.lambda.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_gw_get_visitor_counter" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_visitor_counter.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.lambda.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_gw_post_visitor_counter_increment" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.post_visitor_counter_increment.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.lambda.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_gw_post_unique_visitor_counter_increment" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.post_unique_visitor_counter_increment.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.lambda.execution_arn}/*/*"
}