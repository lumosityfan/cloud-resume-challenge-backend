resource "aws_dynamodb_table" "this" {
  for_each = local.dynamodb_tables

  name         = each.value.name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = each.value.hash_key

  attribute {
    name = each.value.hash_key
    type = "S"
  }

  ttl {
    attribute_name = each.value.ttl
    enabled        = true
  }

  tags = local.tags
}