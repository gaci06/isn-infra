variable "nombre" {
  description = "Se usa en el nombre de la red: vnet-NOMBRE"
  type        = string
}

variable "grupo_recursos" {
  type = string
}

variable "ubicacion" {
  type = string
}

variable "etiquetas" {
  type = map(string)
}

variable "ips_permitidas" {
  description = "IP desde las que se permite SSH"
  type        = list(string)

  validation {
    condition = alltrue([
      for ip in var.ips_permitidas : can(cidrhost("${ip}/32", 0))
    ])
    error_message = "Cada elemento tiene que ser una IP, como 203.0.113.10."
  }

  validation {
    condition     = !contains(var.ips_permitidas, "0.0.0.0")
    error_message = "0.0.0.0 abre la puerta a todo Internet: no se permite."
  }
}
