# Práctica 1.5 - Despliegue de Infraestructura en AWS con Terraform

Despliegue automatizado de una infraestructura en AWS mediante **Terraform**, utilizando variables dinámicas, bloques `data`, subredes calculadas con `cidrsubnet`, reglas de seguridad parametrizadas y creación condicional de recursos.

## Estructura del proyecto

```text
pt-1-5/
├── provider.tf    # Configuración del proveedor AWS
├── variables.tf   # Definición de variables de entrada y valores por defecto
├── main.tf        # Recursos de red (VPC, subredes, IGW, rutas, SG), EC2 y S3 condicional
├── outputs.tf     # Salidas con IDs, bloques CIDR, IPs y estado del bucket S3
├── assets/        # Capturas de pantalla de la ejecución y recursos en AWS
└── README.md      # Documentación de la práctica
```

## Recursos desplegados

* **Red (`VPC`):** VPC principal (`10.0.0.0/16`) con soporte DNS habilitado, un *Internet Gateway* y una tabla de rutas pública (`0.0.0.0/0`).
* **Subredes dinámicas:** Creación parametrizada mediante `count` y `cidrsubnet` de subredes públicas (`10.0.0.0/24`, `10.0.1.0/24`) y privadas (`10.0.10.0/24`, `10.0.11.0/24`) repartidas entre distintas zonas de disponibilidad.
* **Security Group:** Permite tráfico HTTP (`80/tcp`) global, acceso SSH (`22/tcp`) restringido exclusivamente a la IP pública del administrador (`var.my_ip`) y tráfico ICMP interno dentro de la VPC.
* **Instancias EC2:** Instancias Amazon Linux 2023 (`t2.micro`, capa gratuita) distribuidas equitativamente entre las subredes públicas (con IP pública asignada) y las subredes privadas (sin IP pública).
* **Bucket S3 condicional:** Creado únicamente cuando la variable `create_s3_bucket` es `true`.

## Instrucciones de ejecución

1. **Inicializar Terraform:**
   ```bash
   terraform init
   ```

2. **Revisar el plan de ejecución:**
   ```bash
   terraform plan -var="my_ip=$(curl -s ifconfig.me)/32"
   ```

3. **Desplegar la infraestructura:**
   ```bash
   terraform apply -var="my_ip=$(curl -s ifconfig.me)/32"
   ```

4. **Validar despliegue condicional sin bucket S3:**
   ```bash
   terraform apply -var="my_ip=$(curl -s ifconfig.me)/32" -var="create_s3_bucket=false"
   ```

5. **Eliminar todos los recursos al finalizar:**
   ```bash
   terraform destroy -var="my_ip=$(curl -s ifconfig.me)/32"
   ```

## Evidencias del despliegue

### 1. Outputs de Terraform tras `terraform apply`
![Outputs de Terraform](assets/outputs_apply.png)

### 2. VPC y Subredes públicas y privadas
![VPC y Subredes en AWS](assets/vpc_subredes.png)

### 3. Reglas del Security Group
![Reglas de entrada del Security Group](assets/security_group.png)

### 4. Instancias EC2 en ejecución
![Instancias EC2 públicas y privadas](assets/instancias_ec2.png)

### 5. Bucket S3 condicional
![Bucket S3 creado](assets/bucket_s3.png)