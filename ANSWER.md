# Домашнее задание к занятию "`Управляющие конструкции в коде Terraform`" - `Кутейкин Станислав`

**ЗДРАВСТВУЙТЕ!**

---

---

## Задание 1

Тут все было просто

![img1](./img/img1.png)

---

## Задание 2

Скриншот результата создания 4-х ВМ

![img2.1](./img/img2.1.png)

### 2.1

Блок создания count-ом двух ВМ web, чтобы в названиях индексирование начиналось не с нуля, а с единицы, просто приплюсовал к count.index единицу *${count.index + 1}*

```hcl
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
```

Переменные сделал как из пункта 2.2 задания:

```hcl
variable "web_vm" {
  type = list(object({ vm_name = string, cpu = number, ram = number, disk_volume = number, core_fraction = number, disk_type = string }))
}
```

и сами переменные:

```hcl
web_vm = [{
  vm_name       = "web",
  cpu           = 2,
  ram           = 1,
  disk_volume   = 10,
  core_fraction = 20,
  disk_type     = "network-hdd",
}]
```

### 2.2

Создание с метааргументом *for_each* двух ВМ, так как *for_each* принимает либо set либо map, то использую цикл *for*:

```hcl
resource "yandex_compute_instance" "db" {
  for_each = { for vm in var.each_vm : vm.vm_name => vm }

  name        = each.key
  hostname    = each.key
  platform_id = var.vm_web_platform_id
  zone        = var.default_zone

  resources {
    cores         = each.value.cpu
    memory        = each.value.ram
    core_fraction = each.value.core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = each.value.disk_type
      size     = each.value.disk_volume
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
```

Блок переменных для этих ВМ:

```hcl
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
```

### 2.4

ВМ web создаются после ВМ db с помощью *depends_on = [yandex_compute_instance.db]*

### 2.5

Так как в блоке переменной для метаданных нельзя использовать вычисляемые переменные, то ключ просто вынесен в локальные переменные, а переменная *vm_metadata* идет со всеми остальными переменными:

```hcl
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
```

```hcl
locals {
  ssh_key = file("~/.ssh/key-for-yandex.pub")
}
```

---

## Задание 3

Создал 3 одинаковых диска:

```hcl
resource "yandex_compute_disk" "my_disk" {
  count = 3
  name  = "${var.disk.disk_name}-${count.index}"
  type  = var.disk.type
  size  = var.disk.size
  zone  = var.default_zone
}
```

переменные для дисков:

```hcl
disk = {
  disk_name = "disk",
  type      = "network-hdd",
  size      = 1
}
```

Одиночную машину для подключения дисков с динамичным блоком *secondary_disk*:

```hcl
  dynamic "secondary_disk" {
    for_each = yandex_compute_disk.my_disk.*.id
    content {
      disk_id = secondary_disk.value
    }
  }
```

Скриншоты результатов:

![img3.1](./img/img3.1.png)

![img3.2](./img/img3.2.png)

![img3.3](./img/img3.3.png)

---

## Задание 4

Содержимое файла *hosts.tftpl* на момент данного задания:

```hcl
[webservers]
%{ for i in webservers ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["nat_ip_address"]} fqdn=${i["fqdn"]}
${i["name"]}   ansible_host=${i["network_interface"][0]["ip_address"]} fqdn=${i["fqdn"]}
%{~ endfor ~}

[databases]
%{~ for i in databases }
${i["name"]}   ansible_host=${i["network_interface"][0]["nat_ip_address"]} fqdn=${i["fqdn"]}
%{~ endfor }

[storage]
%{~ for i in storage }
${i["name"]}   ansible_host=${i["network_interface"][0]["nat_ip_address"]} fqdn=${i["fqdn"]}
%{~ endfor }
```

Содержимое файла *inventory.tf*:

```hcl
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
```

Добавил *depends_on*, чтобы ресурс ждал создания всех ВМ, а не выдавал ошибку. Скриншот файла *hosts.ini*:

![img4.1](./img/img4.1.png)

---

## Задание 5

Содержимое файла *outputs.tf*:

```hcl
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
```

Скриншот вывода команды *terraform output*:

![img5.1](./img/img5.1.png)

---

## Задание 6

Модифицированный шаблон *hosts.tftpl* с проверкой условия наличия внешнего адреса:

```hcl
[webservers]
%{ for i in webservers ~}
%{if i.network_interface[0].nat == true ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["nat_ip_address"]} fqdn=${i["fqdn"]}
%{else ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["ip_address"]} fqdn=${i["fqdn"]}
%{~ endif ~}
%{~ endfor ~}

[databases]
%{~ for i in databases }
%{if i.network_interface[0].nat == true ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["nat_ip_address"]} fqdn=${i["fqdn"]}
%{~ else ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["ip_address"]} fqdn=${i["fqdn"]}
%{~ endif ~}
%{~ endfor }

[storage]
%{~ for i in storage }
%{if i.network_interface[0].nat == true ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["nat_ip_address"]} fqdn=${i["fqdn"]}
%{~ else ~}
${i["name"]}   ansible_host=${i["network_interface"][0]["ip_address"]} fqdn=${i["fqdn"]}
%{~ endif ~}
%{~ endfor }
```

Результат на скриншоте при указании *nat=false* для ВМ БД:

![img6.2](./img/img6.2.png)

Результат выполнения *ansible-playbook* на хостах webservers:

![img6.1](./img/img6.1.png)

Скриншот с одной из ВМ где видно, что nginx установлен:

![img6.3](./img/img6.3.png)

---

## Задание 7

```hcl
{
  network_id = local.vpc.network_id
  subnet_ids = slice(local.vpc.subnet_ids, 0, 2) + slice(local.vpc.subnet_ids, 3, length(local.vpc.subnet_ids))
  subnet_zones = slice(local.vpc.subnet_zones, 0, 2) + slice(local.vpc.subnet_zones, 3, length(local.vpc.subnet_zones))
}
```

Тут если честно чисто ИИ мне подсказал, но теперь зато я знаю про функцию *slice()*

---

## Задание 8

Шаблон с ошибкой:

```hcl
[webservers]
%{~ for i in webservers ~}
${i["name"]} ansible_host=${i["network_interface"][0]["nat_ip_address"] platform_id=${i["platform_id "]}}
%{~ endfor ~}
```

```hcl
[webservers]
%{~ for i in webservers ~}
${i["name"]} ansible_host=${i["network_interface"][0]["nat_ip_address"]} platform_id=${i["platform_id "]}
%{~ endfor ~}
```

Пояснение. Фигурная скобка *}* находится не там. То есть интерполяция открылась а закрывается в конце строки, а надо тут  *ansible_host=${i["network_interface"][0]["nat_ip_address"]*  <  *}*

---

## Задание 9

Для первой части задания выражение такое:

```hcl
[for i in range(1,100): "rc${i}"]
```

Для второй части задания выражение такое:

```hcl
[for i in range(1,97): "rc${i}" if !( i % 10 == 0 || i % 10 == 7 || i % 10 == 8 || i % 10 == 9) || i == 19]
```

---

**СПАСИБО ЗА ПРОВЕРКУ!**
