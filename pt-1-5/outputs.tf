# ID de la VPC creada
output "vpc_id" {
  description = "ID de la VPC principal"
  value       = aws_vpc.main.id
}

# IDs y bloques CIDR de las subredes públicas
output "public_subnets" {
  description = "Mapa de IDs y CIDR de las subredes públicas"
  value = {
    for idx, subnet in aws_subnet.public :
    subnet.tags["Name"] => {
      id   = subnet.id
      cidr = subnet.cidr_block
      az   = subnet.availability_zone
    }
  }
}

# IDs y bloques CIDR de las subredes privadas
output "private_subnets" {
  description = "Mapa de IDs y CIDR de las subredes privadas"
  value = {
    for idx, subnet in aws_subnet.private :
    subnet.tags["Name"] => {
      id   = subnet.id
      cidr = subnet.cidr_block
      az   = subnet.availability_zone
    }
  }
}

# ID del Security Group creado
output "security_group_id" {
  description = "ID del Security Group de las instancias EC2"
  value       = aws_security_group.ec2_sg.id
}

# IPs públicas y privadas de las instancias EC2 públicas
output "public_ec2_instances" {
  description = "Información de las instancias EC2 públicas"
  value = {
    for idx, inst in aws_instance.public_ec2 :
    inst.tags["Name"] => {
      id         = inst.id
      public_ip  = inst.public_ip
      private_ip = inst.private_ip
    }
  }
}

# IPs privadas de las instancias EC2 privadas
output "private_ec2_instances" {
  description = "Información de las instancias EC2 privadas"
  value = {
    for idx, inst in aws_instance.private_ec2 :
    inst.tags["Name"] => {
      id         = inst.id
      private_ip = inst.private_ip
    }
  }
}

# Output condicional del nombre del bucket S3 (protegido si create_s3_bucket = false)
output "s3_bucket_name" {
  description = "Nombre del bucket S3 creado condicionalmente"
  value       = var.create_s3_bucket ? null_resource.conditional_bucket[0].triggers.bucket_name : "No se ha creado ningún bucket S3 (create_s3_bucket = false)"
}