
# Region de AWS
variable "region" {
  description = "Region de AWS"
  type        = string
  default     = "us-east-1"
}

# AMI de Ubuntu
variable "ami_id" {
  description = "AMI de Ubuntu para las instancias"
  type        = string
  default     = "ami-02fffd5f990bcc920"
}

# Tipo de instancia
variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t2.small"
}

# Par de claves SSH
variable "key_name" {
  description = "Nombre del par de claves de AWS"
  type        = string
  default     = "clave_olga"
}

# IP publica autorizada para SSH
variable "admin_cidr" {
  description = "IP publica autorizada para SSH, con mascara /32"
  type        = string
}
