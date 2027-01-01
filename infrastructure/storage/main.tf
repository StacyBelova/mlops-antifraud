terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.96.0"
    }
  }
}

provider "yandex" {
  zone = "ru-central1-a"
}

resource "yandex_storage_bucket" "antifraud" {
  bucket    = var.bucket_name
  folder_id = var.folder_id
}