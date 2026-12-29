variable "zone" {
  description = "Зона доступности control"
  type        = string
  default     = "ru-central1-a"
}

variable "worker_zone" {
  description = "Зона доступности worker"
  type        = string
  default     = "ru-central1-d"
}

variable "ssh_public_key_path" {
  description = "Публичный SSH-ключ для входа на машины"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "cores" {
  description = "Количество vCPU на каждой машине"
  type        = number
  default     = 2
}

variable "memory" {
  description = "Память на каждой машине, ГБ"
  type        = number
  default     = 4
}

variable "disk_size" {
  description = "Размер диска каждой машины, ГБ"
  type        = number
  default     = 20
}

variable "disk_type" {
  description = "Тип диска: network-hdd или network-ssd"
  type        = string
  default     = "network-hdd"
}
