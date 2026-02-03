resource "local_file" "hosts_templatefile" {
  content = templatefile("${path.module}/hosts.tftpl",

    { webservers = yandex_compute_instance.web,

      databases = values(yandex_compute_instance.db),

  storage = [yandex_compute_instance.storage] })

  filename = "${abspath(path.module)}/hosts.ini"

  depends_on = [
    yandex_compute_instance.web,
    yandex_compute_instance.db,
    yandex_compute_instance.storage
  ]
}




