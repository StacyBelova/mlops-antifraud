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

  anonymous_access_flags {
    read        = true
    list        = true
    config_read = false
  }
}
resource "yandex_storage_bucket_iam_binding" "uploader" {
  bucket = yandex_storage_bucket.antifraud.bucket
  role   = "storage.uploader"

  members = [
    "serviceAccount:ajeubma8aan5vt4gtalo"
  ]
}