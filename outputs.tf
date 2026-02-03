output "info_vm" {
  value = concat(
    [
      for i in yandex_compute_instance.web : {
        "name" = i.name,
        "id"   = i.id,
        "fqdn" = i.fqdn
      }
    ],
    [
      for n in yandex_compute_instance.db : {
        "name" = n.name,
        "id"   = n.id,
        "fqdn" = n.fqdn
      }
    ]
  )
}