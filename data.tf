data "aws_caller_identity" "current" {}

# Archive files
data "archive_file" "resume_summarizer" {
  type = "zip"

  source_dir  = "${path.module}/src"
  output_path = "${path.module}/resume_summarizer.zip"
}

data "archive_file" "get_visitor_counter" {
  type = "zip"

  source_dir  = "${path.module}/src"
  output_path = "${path.module}/get_visitor_counter.zip"
}

data "archive_file" "post_visitor_counter_increment" {
  type = "zip"

  source_dir  = "${path.module}/src"
  output_path = "${path.module}/post_visitor_counter_increment.zip"
}

data "archive_file" "post_unique_visitor_counter_increment" {
  type = "zip"

  source_dir  = "${path.module}/src"
  output_path = "${path.module}/post_unique_visitor_counter_increment.zip"
}