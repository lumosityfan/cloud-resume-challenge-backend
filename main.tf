moved {
  from = aws_dynamodb_table.visitor_counter
  to   = aws_dynamodb_table.this["visitor_counter"]
}
moved {
  from = aws_dynamodb_table.human_or_bot
  to   = aws_dynamodb_table.this["human_or_bot"]
}
moved {
  from = aws_dynamodb_table.unique_visitor_counter
  to   = aws_dynamodb_table.this["unique_visitor_counter"]
}
moved {
  from = aws_dynamodb_table.rate_limiter
  to   = aws_dynamodb_table.this["rate_limiter"]
}