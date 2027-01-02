output "cluster_id" {
  description = "Spark cluster ID"
  value       = yandex_dataproc_cluster.antifraud.id
}

output "cluster_name" {
  description = "Spark cluster name"
  value       = yandex_dataproc_cluster.antifraud.name
}

output "subnet_id" {
  description = "Spark subnet ID"
  value       = yandex_vpc_subnet.spark_subnet.id
}