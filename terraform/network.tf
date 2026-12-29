resource "yandex_vpc_network" "k8s" {
  name = "notes-network"
}

resource "yandex_vpc_subnet" "k8s" {
  name           = "notes-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.k8s.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_subnet" "worker" {
  name           = "notes-subnet-worker"
  zone           = var.worker_zone
  network_id     = yandex_vpc_network.k8s.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_address" "control" {
  name = "notes-control-ip"

  external_ipv4_address {
    zone_id = var.zone
  }
}

resource "yandex_vpc_security_group" "k8s" {
  name       = "notes-k8s"
  network_id = yandex_vpc_network.k8s.id

  ingress {
    description       = "Traffic between cluster nodes"
    protocol          = "ANY"
    from_port         = 0
    to_port           = 65535
    predefined_target = "self_security_group"
  }

  ingress {
    description    = "SSH"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "HTTP"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "Kubernetes API for kubectl and CI/CD"
    protocol       = "TCP"
    port           = 6443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "Outgoing traffic"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
