variable "disk" {
  type = object({
    disk_name = string,
    type      = string,
    size      = number
  })
}

variable "storage_vm" {
  type = list(object({ vm_name = string, cpu = number, ram = number, disk_volume = number, core_fraction = number, disk_type = string }))
}
