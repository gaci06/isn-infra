variable "nombre_cuenta" {
  description = "Cuenta de almacenamiento: única en Azure, minúsculas y números, máx. 24"
  type        = string
}

variable "nombre_pg" {
  description = "Servidor PostgreSQL: único en Azure"
  type        = string
}

variable "pg_usuario" {
  type = string
}

variable "pg_bd" {
  type = string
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
  description = "IP que pueden entrar a PostgreSQL"
  type        = list(string)
}
