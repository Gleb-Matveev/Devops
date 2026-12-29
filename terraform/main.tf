locals {
  control_private_ip = "10.10.0.10"
  worker_private_ip  = "10.10.1.11"
  control_public_ip  = yandex_vpc_address.control.external_ipv4_address[0].address
  ssh_public_key     = trimspace(file(pathexpand(var.ssh_public_key_path)))
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts-oslogin"
}

resource "random_password" "k3s_token" {
  length  = 48
  special = false
}

resource "yandex_compute_instance" "control" {
  name        = "control"
  hostname    = "control"
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores  = var.cores
    memory = var.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.disk_size
      type     = var.disk_type
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.k8s.id
    ip_address         = local.control_private_ip
    nat                = true
    nat_ip_address     = local.control_public_ip
    security_group_ids = [yandex_vpc_security_group.k8s.id]
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud-init/control.yaml.tftpl", {
      ssh_public_key = local.ssh_public_key
      k3s_token      = random_password.k3s_token.result
      public_ip      = local.control_public_ip
    })
  }

  lifecycle {
    ignore_changes = [boot_disk[0].initialize_params[0].image_id]
  }
}

resource "yandex_compute_instance" "worker" {
  name        = "worker"
  hostname    = "worker"
  platform_id = "standard-v3"
  zone        = var.worker_zone

  resources {
    cores  = var.cores
    memory = var.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.disk_size
      type     = var.disk_type
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.worker.id
    ip_address         = local.worker_private_ip
    nat                = true
    security_group_ids = [yandex_vpc_security_group.k8s.id]
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud-init/worker.yaml.tftpl", {
      ssh_public_key     = local.ssh_public_key
      k3s_token          = random_password.k3s_token.result
      control_private_ip = local.control_private_ip
    })
  }

  lifecycle {
    ignore_changes = [boot_disk[0].initialize_params[0].image_id]
  }

  depends_on = [yandex_compute_instance.control]
}
