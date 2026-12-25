# AWS IAM Roles
data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name = "lambda_function"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role" "lambda_get_role" {
  name = "lambda_get_role"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role" "lambda_post_role" {
  name = "lambda_post_role"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

# AWS IAM Role Policies
resource "aws_iam_role_policy" "bedrock_inference_profile_lambda_exec" {
  name = "bedrock-inference-profile-lambda_exec"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["bedrock:InvokeModel"]
        Resource = local.bedrock_resources
      }
    ]
  })
}

resource "aws_iam_role_policy" "bedrock_inference_profile_lambda_post_role" {
  name = "bedrock-inference-profile-lambda-post-role"
  role = aws_iam_role.lambda_post_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["bedrock:InvokeModel"]
        Resource = local.bedrock_resources
      }
    ]
  })
}

resource "aws_iam_role_policy" "get_policy" {
  name = "get_read_only_policy"
  role = aws_iam_role.lambda_get_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem"]
        Resource = aws_dynamodb_table.this["visitor_counter"].arn
      }
    ]
  })
}

resource "aws_iam_role_policy" "post_policy" {
  name = "post_write_only_policy"
  role = aws_iam_role.lambda_post_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:PutItem"]
        Resource = aws_dynamodb_table.this["visitor_counter"].arn
      },
      {
        Effect   = "Allow"
        Action   = ["dynamodb:PutItem"]
        Resource = aws_dynamodb_table.this["human_or_bot"].arn
      },
      {
        Effect   = "Allow",
        Action   = ["dynamodb:UpdateItem"]
        Resource = aws_dynamodb_table.this["visitor_counter"].arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "get_basic_execution" {
  role       = aws_iam_role.lambda_get_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "post_basic_execution" {
  role       = aws_iam_role.lambda_post_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "rate_limiter_lambda_exec" {
  name = "rate-limiter-lambda-exec"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:UpdateItem"]
        Resource = aws_dynamodb_table.this["rate_limiter"].arn
      }
    ]
  })
}

resource "aws_iam_role_policy" "rate_limiter_lambda_post" {
  name = "rate-limiter-lambda-post"
  role = aws_iam_role.lambda_post_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["dynamodb:UpdateItem"],
      Resource = aws_dynamodb_table.this["rate_limiter"].arn
    }]
  })
}
resource "aws_iam_role_policy" "unique_visitor_dynamodb_policy" {
  name = "unique_visitor_dynamodb_policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Scan"
        ]
        Resource = [
          aws_dynamodb_table.this["unique_visitor_counter"].arn,
          aws_dynamodb_table.this["visitor_counter"].arn
        ]
      }
    ]
  })
}
