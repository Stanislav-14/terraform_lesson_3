resource "yandex_compute_disk" "my_disk" {
  count = 3
  name  = "${var.disk.disk_name}-${count.index}"
  type  = var.disk.type
  size  = var.disk.size
  zone  = var.default_zone
}

resource "yandex_compute_instance" "storage" {

  name        = var.storage_vm[0].vm_name
  hostname    = var.storage_vm[0].vm_name
  platform_id = var.vm_web_platform_id
  zone        = var.default_zone


  resources {
    cores         = var.storage_vm[0].cpu
    memory        = var.storage_vm[0].ram
    core_fraction = var.storage_vm[0].core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = var.storage_vm[0].disk_type
      size     = var.storage_vm[0].disk_volume
    }
  }

  dynamic "secondary_disk" {
    for_each = yandex_compute_disk.my_disk.*.id
    content {
      disk_id = secondary_disk.value
    }
  }

  scheduling_policy {
    preemptible = true
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.example.id]
  }

  metadata = {
    serial-port-enable = var.vm_metadata.vm.serial_port
    ssh-keys           = "${var.vm_metadata.vm.user_name}:${local.ssh_key}"
  }
}