variable "aws_region" {
  description = "Región de AWS donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre base del proyecto para etiquetar recursos"
  type        = string
  default     = "dolibarr-erp"
}

variable "db_name" {
  description = "Nombre de la base de datos en RDS"
  type        = string
  default     = "dolibarr"
}

variable "db_username" {
  description = "Usuario administrador de la base de datos"
  type        = string
  default     = "dolibarr_admin"
}

variable "db_password" {
  description = "Contraseña de la base de datos y del usuario admin de Dolibarr (mínimo 8 caracteres)"
  type        = string
  sensitive   = true
}
