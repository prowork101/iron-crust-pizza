output "assets_bucket_id" {
  value = aws_s3_bucket.assets.id
}

output "web_bucket_id" {
  value = aws_s3_bucket.web.id
}

output "web_bucket_arn" {
  value = aws_s3_bucket.web.arn
}

output "web_regional_domain_name" {
  value = aws_s3_bucket.web.bucket_regional_domain_name
}
