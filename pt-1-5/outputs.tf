# Output con IDs, IPs públicas e IPs privadas de las instancias EC2 públicas
output "public_instances_info" {
  description = "ID, IP pública e IP privada de las instancias en subredes públicas"
  value = [
    for instance in aws_instance.public_ec2 : {
      id         = instance.id
      public_ip  = instance.public_ip
      private_ip = instance.private_ip
    }
  ]
}

# Output con IDs, IPs públicas (null) e IPs privadas de las instancias EC2 privadas
output "private_instances_info" {
  description = "ID, IP pública e IP privada de las instancias en subredes privadas"
  value = [
    for instance in aws_instance.private_ec2 : {
      id         = instance.id
      public_ip  = instance.public_ip
      private_ip = instance.private_ip
    }
  ]
}

# Output condicional del nombre del bucket S3 (protegido si create_s3_bucket = false)
output "s3_bucket_name" {
  description = "Nombre del bucket S3 creado condicionalmente"
  value       = var.create_s3_bucket ? aws_s3_bucket.conditional_bucket[0].bucket : "No se ha creado ningún bucket S3 (create_s3_bucket = false)"
}