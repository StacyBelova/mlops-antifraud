output "bucket_name" {
  description = "Created S3 bucket name"
  value       = yandex_storage_bucket.antifraud.bucket
}

output "bucket_uri" {
  description = "S3 URI of the bucket"
  value       = "s3://${yandex_storage_bucket.antifraud.bucket}"
}