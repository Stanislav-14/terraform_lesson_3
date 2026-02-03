each_vm = [{
  vm_name       = "main",
  cpu           = 4,
  ram           = 2,
  disk_volume   = 20,
  core_fraction = 20,
  disk_type     = "network-hdd",
  },
  {
    vm_name       = "replica",
    cpu           = 2,
    ram           = 1,
    disk_volume   = 10,
    core_fraction = 20,
    disk_type     = "network-hdd",
  }
]

web_vm = [{
  vm_name       = "web",
  cpu           = 2,
  ram           = 1,
  disk_volume   = 10,
  core_fraction = 20,
  disk_type     = "network-hdd",
}]

disk = {
  disk_name = "disk",
  type      = "network-hdd",
  size      = 1
}

storage_vm = [{
  vm_name       = "storage",
  cpu           = 2,
  ram           = 1,
  disk_volume   = 10,
  core_fraction = 20,
  disk_type     = "network-hdd"
}]