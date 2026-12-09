# Práctica 1.5 — Despliegue Modularizado y Condicional en AWS con Terraform

Despliegue parametrizado en AWS mediante **Terraform** utilizando múltiples archivos (`provider.tf`, `variables.tf`, `main.tf`, `outputs.tf`), creación dinámica de subredes públicas y privadas mediante bucles `count` y `cidrsubnet()`, reparto de instancias EC2, reglas estrictas de Security Group y creación condicional de un bucket S3.

## Estructura del Proyecto

* `provider.tf`: Configuración del proveedor AWS con la región parametrizada.
* `variables.tf`: Declaración de las 9 variables de entrada con sus tipos y valores por defecto.
* `main.tf`: Definición de VPC, subredes públicas/privadas, IGW, tabla de rutas, Security Group, instancias EC2 y bucket S3 condicional.
* `outputs.tf`: Salidas estructuradas con los datos de red de las instancias y el nombre del bucket S3.

## Instrucciones de Ejecución

```bash
# 1. Inicializar Terraform
terraform init

# 2. Validar sintaxis y revisar plan de ejecución (restringiendo SSH a tu IP pública)
terraform plan -var="my_ip=TU_IP_PUBLICA/32"

# 3. Desplegar infraestructura con bucket S3 activado (true por defecto)
terraform apply -var="my_ip=TU_IP_PUBLICA/32"

# 4. Probar despliegue sin crear bucket S3
terraform apply -var="create_s3_bucket=false"

# 5. Eliminar toda la infraestructura al finalizar
terraform destroy