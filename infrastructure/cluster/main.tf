# Existing VPC network
data "yandex_vpc_network" "default" {
  name = "default"
}

# NAT gateway
resource "yandex_vpc_gateway" "nat_gateway" {
  name = "antifraud-nat-gateway"

  shared_egress_gateway {}
}

# Route table
resource "yandex_vpc_route_table" "route_table" {
  name       = "antifraud-route-table"
  network_id = data.yandex_vpc_network.default.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gateway.id
  }
}

# Dedicated subnet for Spark cluster
resource "yandex_vpc_subnet" "spark_subnet" {
  name           = "antifraud-spark-subnet"
  zone           = var.zone
  network_id     = data.yandex_vpc_network.default.id
  v4_cidr_blocks = ["10.140.0.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}
# Service account for Spark cluster
resource "yandex_iam_service_account" "spark_sa" {
  name        = "antifraud-spark-sa"
  description = "Service account for antifraud Spark cluster"
}

# Data Processing permissions
resource "yandex_resourcemanager_folder_iam_member" "dataproc_agent" {
  folder_id = data.yandex_vpc_network.default.folder_id
  role      = "dataproc.agent"
  member    = "serviceAccount:${yandex_iam_service_account.spark_sa.id}"
}

# Read access to the dataset
resource "yandex_storage_bucket_iam_binding" "spark_reader" {
  bucket = var.bucket_name
  role   = "storage.viewer"

  members = [
    "serviceAccount:${yandex_iam_service_account.spark_sa.id}"
  ]
}
# Security group for Spark cluster
resource "yandex_vpc_security_group" "spark_sg" {
  name       = "antifraud-spark-sg"
  network_id = data.yandex_vpc_network.default.id
  # SSH access from my computer
  ingress {
    protocol       = "TCP"
    description    = "SSH access"
    port           = 22
    v4_cidr_blocks = ["${var.ssh_allowed_ip}/32"]
  }

  # Internal cluster communication
  ingress {
    protocol          = "ANY"
    description       = "Internal cluster traffic"
    predefined_target = "self_security_group"
    from_port         = 0
    to_port           = 65535
  }

  # Outgoing traffic
  egress {
    protocol       = "ANY"
    description    = "Outgoing traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}
# Spark cluster
resource "yandex_dataproc_cluster" "antifraud" {
  name               = var.cluster_name
  description        = "Spark cluster for antifraud ML project"
  service_account_id = yandex_iam_service_account.spark_sa.id
  zone_id            = var.zone
  security_group_ids = [yandex_vpc_security_group.spark_sg.id]

  depends_on = [
    yandex_resourcemanager_folder_iam_member.dataproc_agent,
    yandex_storage_bucket_iam_binding.spark_reader
  ]

  cluster_config {
    version_id = "2.1"

    hadoop {
      services = ["HDFS", "YARN", "SPARK"]

      ssh_public_keys = [
        trimspace(file(pathexpand("~/.ssh/otus_antifraud.pub")))
      ]
    }

    subcluster_spec {
      name = "master"
      role = "MASTERNODE"

      resources {
        resource_preset_id = var.master_resources.resource_preset_id
        disk_type_id       = "network-ssd"
        disk_size          = var.master_resources.disk_size
      }

      subnet_id        = yandex_vpc_subnet.spark_subnet.id
      hosts_count      = 1
      assign_public_ip = true
    }

    subcluster_spec {
      name = "data"
      role = "DATANODE"

      resources {
        resource_preset_id = var.data_resources.resource_preset_id
        disk_type_id       = "network-ssd"
        disk_size          = var.data_resources.disk_size
      }

      subnet_id        = yandex_vpc_subnet.spark_subnet.id
      hosts_count      = var.data_resources.hosts_count
      assign_public_ip = false
    }
  }
}