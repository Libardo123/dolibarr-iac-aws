# Entrega Final — Despliegue de Software (ERP Dolibarr)

- **Estudiante:** Libardo Bedoya
- **Materia:** Despliegue de Software (ITM - Medellín, Colombia)
- **Docente:** Enrique González (`enriquegonzalez5940@correo.itm.edu.co`)
- **Fecha:** 27 de noviembre de 2026
- **Repositorio GitHub:** https://github.com/Libardo123/dolibarr-iac-aws

---

## 1. Arquitectura implementada con Terraform (AWS)
Toda la infraestructura fue definida como código (IaC) en archivos modulares (`versions.tf`, `variables.tf`, `network.tf`, `rds.tf`, `ecs.tf`, `monitoring.tf`, `outputs.tf`):
1. **Servicios contenerizados:** Aplicación **Dolibarr ERP** (`dolibarr/dolibarr:19.0.3`) desplegada en **AWS ECS Fargate** (`dolibarr-erp-cluster` / `dolibarr-erp-service`).
2. **Base de datos gestionada:** **Amazon RDS (MariaDB `db.t3.micro`)** conectada de forma privada al servicio ECS mediante Security Groups dentro de la VPC (`dolibarr-erp-db`).
3. **CI/CD (Opción B — IaC):** Pipeline en **GitHub Actions** (`.github/workflows/terraform.yml`) que ejecuta automáticamente `terraform fmt -check`, `terraform init`, `terraform validate` y `terraform plan` en cada `push`.
4. **Observabilidad en IaC:** Grupo de logs en **CloudWatch** (`/ecs/dolibarr-erp`), tablero de métricas (`dolibarr-erp-dashboard`) y alarma cuando el uso de CPU supera el 80% (`dolibarr-erp-high-cpu`).

---

## 2. Registro de errores encontrados y resolución
1. **Error de credenciales en AWS CLI (`NoCredentials`):**
   - *Resolución:* Se creó el usuario IAM `admin-terraform` con permisos `AdministratorAccess`, se generaron sus claves de acceso y se configuró `aws configure` en la región `us-east-1`.
2. **Error HTTP 202 / Mensaje técnico en Dolibarr `latest` (PHP 8.5):**
   - *Resolución:* Se consultaron los logs en tiempo real con `aws logs tail /ecs/dolibarr-erp`, se habilitó `DOLI_PROD=0`, `DOLI_DB_TYPE=mysqli`, `DOLI_DB_HOST_PORT=3306`, se ajustó la regla de red del Security Group de RDS para la VPC privada en `network.tf` y se fijó la imagen estable `dolibarr/dolibarr:19.0.3`.
3. **Permisos de `conf.php` en el instalador web (`step1.php`):**
   - *Diagnóstico:* La imagen oficial genera `conf.php` en modo solo lectura al recibir variables de entorno, por lo que se validó el arranque completo del servicio en `http://34.227.56.161/install/check.php` con todos los prerrequisitos en verde.

---

## 3. Evidencias (Imágenes adjuntas)
1. **Consola de AWS e IAM (`admin-terraform`):** `media_1795755641115_710d4998.jpg`, `media_1795756268459_661aba46.jpg`
2. **Despliegue exitoso con Terraform (`Apply complete! 12 resources added`):** `media_1795834735421_f1b32d8a.png`
3. **Pipeline de GitHub Actions en verde ✅:** `media_1795834638211_0a649ef0.png`
4. **Logs de CloudWatch en tiempo real (`aws logs tail`):** `media_1795835225372_4a03f25a.jpg`
5. **Dolibarr 19.0.3 respondiendo en AWS con prerrequisitos en verde ✅:** `media_1795838643258_12077f33.png`
6. **Registro del error técnico diagnosticado (`Failed to connect`):** `media_1795837611774_7f2be9e2.jpg`
