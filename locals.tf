locals {
  bedrock_resources = [
    "arn:aws:bedrock:*::foundation-model/anthropic.claude-haiku-4-5-20251001-v1:0",
    "arn:aws:bedrock:*:${data.aws_caller_identity.current.account_id}:inference-profile/*"
  ]

  runtime = "python3.13"

  timeout   = 30
  retention = 30

  allow_origins = [
    "https://www.jeffxieresumewebsite.com",
    "https://jeffxieresumewebsite.com",
    "http://localhost:3000",
    "http://localhost:5500",
    "http://localhost:8000",
    "http://127.0.0.1:8000",
    "http://127.0.0.1:5500"
  ]
  allow_methods = ["GET", "POST", "OPTIONS"]
  allow_headers = ["Content-Type", "Cache-Control"]
  max_age       = 300

  tags = {
    Name        = "cloud-resume-challenge"
    Environment = "production"
  }

  dynamodb_tables = {
    visitor_counter = {
      name     = "visitor-counter"
      hash_key = "id"
      ttl      = "TimeToExist"
    }
    human_or_bot = {
      name     = "human-or-bot"
      hash_key = "ip_address"
      ttl      = "TimeToExist"
    }
    unique_visitor_counter = {
      name     = "unique-visitor-counter"
      hash_key = "ip_address"
      ttl      = "TimeToExist"
    }
    rate_limiter = {
      name     = "rate-limiter"
      hash_key = "rate_key"
      ttl      = "expire_at"
    }
  }
}

