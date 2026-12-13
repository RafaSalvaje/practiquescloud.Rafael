# Obtener las zonas de disponibilidad principales permitidas en AWS Academy (Free Tier)
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-name"
    values = ["us-east-1a", "us-east-1b", "us-east-1c"]
  }
}

# Obtener automáticamente la última AMI oficial de Amazon Linux 2023 permitida en AWS Academy
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 1. Creación de la VPC principal con el CIDR definido en variables
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "${var.project_name}-vpc"
    Project = var.project_name
  }
}

# 2. Creación dinámica de subredes públicas usando count y cidrsubnet sin solapamiento
resource "aws_subnet" "public" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.project_name}-public-subnet-${count.index + 1}"
    Project = var.project_name
  }
}

# 3. Creación dinámica de subredes privadas usando count y cidrsubnet sin solapamiento
resource "aws_subnet" "private" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  availability_zone       = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  map_public_ip_on_launch = false

  tags = {
    Name    = "${var.project_name}-private-subnet-${count.index + 1}"
    Project = var.project_name
  }
}

# 4. Creación del Internet Gateway vinculado a la VPC
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-igw"
    Project = var.project_name
  }
}

# 5. Tabla de rutas pública con ruta por defecto (0.0.0.0/0) hacia el Internet Gateway
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name    = "${var.project_name}-public-rt"
    Project = var.project_name
  }
}

# 6. Asociación de la tabla de rutas pública a todas las subredes públicas
resource "aws_route_table_association" "public_assoc" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_rt.id

  depends_on = [aws_subnet.public, aws_route_table.public_rt]
}

# 7. Security Group con reglas HTTP, SSH restringido a my_ip e ICMP interno de la VPC
resource "aws_security_group" "ec2_sg" {
  name        = "${var.project_name}-sg"
  description = "Permite HTTP global, SSH desde my_ip e ICMP solo dentro de la VPC"
  vpc_id      = aws_vpc.main.id

  # Regla 1: HTTP (puerto 80) permitido desde cualquier IP
  ingress {
    description = "HTTP desde cualquier IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regla 2: SSH (puerto 22) permitido únicamente desde var.my_ip
  ingress {
    description = "SSH desde IP autorizada"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # Regla 3: ICMP permitido únicamente desde IPs internas de la VPC
  ingress {
    description = "ICMP interno dentro de la VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Regla 4: Todo el tráfico de salida permitido hacia cualquier destino
  egress {
    description = "Salida total a Internet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-sg"
    Project = var.project_name
  }
}

# 8. Instancias EC2 públicas repartidas equitativamente entre las subredes públicas (Free Tier)
resource "aws_instance" "public_ec2" {
  count                       = var.subnet_count * var.instance_count
  ami                         = var.instance_ami != "" ? var.instance_ami : data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[count.index % var.subnet_count].id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = "vockey"

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
  }

  depends_on = [aws_route_table_association.public_assoc, aws_security_group.ec2_sg]

  tags = {
    Name    = "${var.project_name}-public-ec2-${count.index + 1}"
    Project = var.project_name
  }
}

# 9. Instancias EC2 privadas repartidas equitativamente entre las subredes privadas sin IP pública (Free Tier)
resource "aws_instance" "private_ec2" {
  count                       = var.subnet_count * var.instance_count
  ami                         = var.instance_ami != "" ? var.instance_ami : data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private[count.index % var.subnet_count].id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = false
  key_name                    = "vockey"

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
  }

  depends_on = [aws_subnet.private, aws_security_group.ec2_sg]

  tags = {
    Name    = "${var.project_name}-private-ec2-${count.index + 1}"
    Project = var.project_name
  }
}

# 10. Creación condicional del bucket S3 en minúsculas si create_s3_bucket es true
resource "null_resource" "conditional_bucket" {
  count = var.create_s3_bucket ? 1 : 0

  triggers = {
    bucket_name = lower("${var.project_name}-bucket-s3-2026")
    region      = var.region
  }

  provisioner "local-exec" {
    command = "aws s3api create-bucket --bucket ${self.triggers.bucket_name} --region ${self.triggers.region}"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "aws s3api delete-bucket --bucket ${self.triggers.bucket_name} --region ${self.triggers.region}"
  }
}