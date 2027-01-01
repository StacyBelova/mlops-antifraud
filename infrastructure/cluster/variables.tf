variable "zone" {
  description = "Availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "cluster_name" {
  description = "Data Processing cluster name"
  type        = string
  default     = "antifraud-spark-cluster"
}

variable "bucket_name" {
  description = "Existing S3 bucket"
  type        = string
  default     = "stacybelova-mlops-antifraud-otus"
}

variable "master_resources" {
  description = "Master node configuration"
  type = object({
    resource_preset_id = string
    disk_size          = number
  })

  default = {
    resource_preset_id = "s3-c2-m8"
    disk_size          = 40
  }
}

variable "data_resources" {
  description = "Data nodes configuration"
  type = object({
    resource_preset_id = string
    disk_size          = number
    hosts_count        = number
  })

  default = {
    resource_preset_id = "s3-c4-m16"
    disk_size          = 128
    hosts_count        = 3
  }
}
variable "ssh_allowed_ip" {
  description = "Public IPv4 address allowed for SSH access"
  type        = string

  validation {
    condition     = can(cidrnetmask("${var.ssh_allowed_ip}/32"))
    error_message = "Enter a valid IPv4 address."
  }
}