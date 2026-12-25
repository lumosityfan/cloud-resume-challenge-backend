resource "random_pet" "lambda_bucket_name" {
  prefix = "cloud-resume-challenge"
  length = 4
}

resource "aws_s3_bucket" "lambda_bucket" {
  bucket = random_pet.lambda_bucket_name.id
}

resource "aws_s3_bucket_ownership_controls" "lambda_bucket" {
  bucket = aws_s3_bucket.lambda_bucket.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "lambda_bucket" {
  depends_on = [aws_s3_bucket_ownership_controls.lambda_bucket]

  bucket = aws_s3_bucket.lambda_bucket.id
  acl    = "private"
}

resource "aws_s3_object" "resume_summarizer" {
  bucket = aws_s3_bucket.lambda_bucket.id

  key    = "resume_summarizer.zip"
  source = data.archive_file.resume_summarizer.output_path
  etag   = filemd5(data.archive_file.resume_summarizer.output_path)
}

resource "aws_s3_object" "get_visitor_counter" {
  bucket = aws_s3_bucket.lambda_bucket.id

  key    = "get_visitor_counter.zip"
  source = data.archive_file.get_visitor_counter.output_path
  etag   = filemd5(data.archive_file.get_visitor_counter.output_path)
}

resource "aws_s3_object" "post_visitor_counter_increment" {
  bucket = aws_s3_bucket.lambda_bucket.id

  key    = "post_visitor_counter_increment.zip"
  source = data.archive_file.post_visitor_counter_increment.output_path
  etag   = filemd5(data.archive_file.post_visitor_counter_increment.output_path)
}

resource "aws_s3_object" "post_unique_visitor_counter_increment" {
  bucket = aws_s3_bucket.lambda_bucket.id

  key    = "post_unique_visitor_counter_increment.zip"
  source = data.archive_file.post_unique_visitor_counter_increment.output_path
  etag   = filemd5(data.archive_file.post_unique_visitor_counter_increment.output_path)
}