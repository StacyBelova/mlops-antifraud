variable "bucket_name" {
  description = "Name of the S3 bucket for antifraud data"
  type        = string
  default     = "stacybelova-mlops-antifraud-otus"
}
variable "folder_id" {
  description = "Yandex Cloud folder ID"
  type        = string
}