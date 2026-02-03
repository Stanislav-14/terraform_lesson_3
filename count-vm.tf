resource "yandex_compute_instance" "web" {
  depends_on = [yandex_compute_instance.db]
  count      = 2

  name        = "${var.web_vm[0].vm_name}-${count.index + 1}"
  hostname    = "${var.web_vm[0].vm_name}-${count.index + 1}"
  platform_id = var.vm_web_platform_id
  zone        = var.default_zone


  resources {
    cores         = var.web_vm[0].cpu
    memory        = var.web_vm[0].ram
    core_fraction = var.web_vm[0].core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = var.web_vm[0].disk_type
      size     = var.web_vm[0].disk_volume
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