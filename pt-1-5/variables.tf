# Región donde se desplegará la infraestructura
variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

# Nombre del proyecto para etiquetas y nomenclatura de recursos
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "rafael-pt1-5"
}

# Número de instancias EC2 a desplegar por cada subred
variable "instance_count" {
  description = "Define cuántas instancias se crean por cada subnet"
  type        = number
  default     = 1
}

# Número de subredes por cada tipo (públicas y privadas)
variable "subnet_count" {
  description = "Define cuántas subnets hay por cada tipo (privadas y públicas)"
  type        = number
  default     = 2
}

# Tipo de instancia EC2
variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

# AMI de Amazon Linux 2023 en us-east-1 (se puede sobreescribir o dejar por defecto)
variable "instance_ami" {
  description = "Cadena de texto representando la imagen AMI de AWS"
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

# Control condicional para crear o no el bucket S3
variable "create_s3_bucket" {
  description = "Booleano para crear el bucket S3 condicionalmente"
  type        = bool
  default     = true
}

# Bloque CIDR de la VPC (10.0.0.0 con máscara 255.255.0.0)
variable "vpc_cidr" {
  description = "Red en notación CIDR para la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Red CIDR autorizada para conectarse por SSH (por defecto todas las redes)
variable "my_ip" {
  description = "Red en notación CIDR permitida para conexión SSH"
  type        = string
  default     = "0.0.0.0/0"
}