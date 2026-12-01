variable "subscription_id" {
  description = "Id de tu suscripción de Azure for Students"
  type        = string
}

variable "location" {
  description = "Región donde se crea todo (una de TUS regiones permitidas)"
  type        = string
}

variable "alias" {
  description = "Tu alias: solo minúsculas y números, por ejemplo pes27"
  type        = string

  # Va dentro del nombre de la cuenta de almacenamiento (st<alias>lab7), que en Azure
  # solo admite minúsculas y números y es única en todo Azure
  validation {
    condition     = can(regex("^[a-z0-9]{3,10}$", var.alias))
    error_message = "El alias solo puede tener minúsculas y números, de 3 a 10 caracteres (por ejemplo pes27)."
  }
}

variable "ips_permitidas" {
  description = "IP públicas desde las que se puede entrar por SSH y a PostgreSQL"
  type        = list(string)
}

variable "vm_size" {
  description = "Tamaño de la VM (el que te funcionó en labs anteriores)"
  type        = string
}

variable "clave_ssh" {
  description = "Contenido de tu clave pública SSH (empieza por ssh-rsa)"
  type        = string
}

variable "ids_acceso_blob" {
  description = "Ids de objeto de las personas del grupo"
  type        = list(string)
}
