variable "nombre" {
  description = "Nombre de la VM. La IP y la tarjeta de red se llaman pip-NOMBRE y nic-NOMBRE"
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

variable "subnet_id" {
  description = "Subred donde se conecta la VM"
  type        = string
}

variable "tamano" {
  type = string
}

variable "clave_ssh" {
  description = "Contenido de tu clave pública SSH"
  type        = string
}

variable "cloud_init" {
  description = "Contenido de cloud-init ya rellenado"
  type        = string
  sensitive   = true
}
