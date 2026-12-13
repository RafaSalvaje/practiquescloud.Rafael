# Región de AWS donde se desplegará la infraestructura
variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

# Nombre base del proyecto para etiquetar y nombrar recursos
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "rafael-pt1-5"
}

# Bloque CIDR principal de la VPC
variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Número de subredes públicas y privadas a crear
variable "subnet_count" {
  description = "Número de subredes públicas y privadas"
  type        = number
  default     = 2
}

# Número de instancias EC2 por cada subred
variable "instance_count" {
  description = "Número de instancias EC2 por subred"
  type        = number
  default     = 1
}

# Tipo de instancia EC2
variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

# AMI personalizada (si se deja por defecto, main.tf obtiene la última Amazon Linux 2023 permitida)
variable "instance_ami" {
  description = "ID de la AMI para las instancias EC2"
  type        = string
  default     = ""
}

# Red CIDR permitida para conexión SSH (por defecto todas las redes, se restringe al desplegar)
variable "my_ip" {
  description = "Red en notación CIDR con acceso SSH permitido"
  type        = string
  default     = "0.0.0.0/0"
}

# Variable booleana para crear o no el bucket S3 condicional
variable "create_s3_bucket" {
  description = "Indica si se debe crear el bucket S3"
  type        = bool
  default     = true
}