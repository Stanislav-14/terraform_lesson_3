variable "cloud_id" {
  type    = string
  default = "b1gpt9ji7bna835e57op"
}
variable "folder_id" {
  type    = string
  default = "b1gcueo7ju4uif0skn7d"
}

variable "default_zone" {
  type        = string
  default     = "ru-central1-a"
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
}
variable "default_cidr" {
  type        = list(string)
  default     = ["10.0.1.0/24"]
  description = "https://cloud.yandex.ru/docs/vpc/operations/subnet-create"
}

variable "vpc_name" {
  type        = string
  default     = "develop"
  description = "VPC network&subnet name"
}

variable "vm_web_platform_id" {
  type        = string
  default     = "standard-v3"
  description = "VM platform id"
}

variable "vm_web_family_image" {
  type        = string
  default     = "ubuntu-2404-lts-oslogin"
  description = "VM image family"
}

