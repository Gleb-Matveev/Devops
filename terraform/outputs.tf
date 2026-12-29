output "control_public_ip" {
  description = "Публичный IP control: приложение, SSH и Kubernetes API"
  value       = local.control_public_ip
}

output "worker_public_ip" {
  description = "Публичный IP worker"
  value       = yandex_compute_instance.worker.network_interface[0].nat_ip_address
}
