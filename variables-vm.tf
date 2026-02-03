variable "each_vm" {
  type = list(object({ vm_name = string, cpu = number, ram = number, disk_volume = number, core_fraction = number, disk_type = string }))
}

variable "web_vm" {
  type = list(object({ vm_name = string, cpu = number, ram = number, disk_volume = number, core_fraction = number, disk_type = string }))
}

variable "vm_metadata" {
  type = map(object({
    user_name   = string
    serial_port = number
  }))
  default = {
    vm = {
      user_name   = "ubuntu"
      serial_port = 1
    }
  }
  description = "Blok metadata variables"
}