# Manual Paso a Paso — Despliegue de Dolibarr ERP en AWS con Terraform y CI/CD

## Reglas de trabajo
- **Progresivo:** Siempre trabajar sobre lo que ya está hecho; nunca destruir ni rehacer desde cero lo que ya funciona.
- **Evidencias:** Cada paso importante queda documentado con su imagen correspondiente para el informe final.

---

## Paso 1: Recuperar acceso a la cuenta de AWS
- Se ubicó el correo de bienvenida de AWS en Gmail con **\$100 USD en créditos** disponibles.
- Imagen de referencia: `media_1795755183897_4aca1d19.jpg`

## Paso 2: Configurar autenticación de dos factores (MFA) en AWS
- Al iniciar sesión como *Root user*, AWS solicita configurar MFA.
- Imagen de referencia: `media_1795755285953_b8f8e47a.jpg`
- **Cómo completarlo:**
  1. En **MFA device name**, escribir un nombre (ej. `mi-celular`).
  2. Elegir **Authenticator app** (código QR).
  3. Escanear el QR con Google Authenticator o Microsoft Authenticator e ingresar los 2 códigos consecutivos.

## Paso 3: Ingreso exitoso a la Consola de AWS
- Se ingresó correctamente a la consola de AWS en la región **Norte de Virginia (`us-east-1`)**.
- Imagen de referencia: `media_1795755641115_710d4998.jpg`

## Paso 4: Creación de usuario IAM y conexión con `aws-cli`
- Se creó el usuario **`admin-terraform`** con la política **`AdministratorAccess`**.
- Se generó su **Clave de acceso (Access Key)** para CLI.
- Se configuró el computador con `aws configure` en la región **`us-east-1`** y formato **`json`**.
- Imágenes de referencia: `media_1795756006430_e25bb0a1.jpg`, `media_1795756195826_f6471a98.png`, `media_1795756268459_661aba46.jpg`, `media_1795756481750_d15f7e76.jpg`
- Verificación exitosa con `aws sts get-caller-identity` (`Account: 901454175052`, `Arn: arn:aws:iam::901454175052:user/admin-terraform`).

## Paso 5: Creación de infraestructura como código (Terraform)
- Se crearon los archivos modulares en Terraform:
  - `versions.tf`, `variables.tf`, `network.tf`, `rds.tf`, `ecs.tf`, `monitoring.tf`, `outputs.tf`, `terraform.tfvars.example`, `.gitignore`.
- Arquitectura: **ECS Fargate** (`dolibarr/dolibarr:latest`) + **RDS MariaDB** (`db.t3.micro`) + **CloudWatch** (Logs, Dashboard y Alarma CPU > 80%).

## Paso 6: Despliegue en AWS y CI/CD en GitHub Actions
- Se ejecutó `terraform init`, `terraform validate` y `terraform apply` creando **12 recursos** en AWS (ECS Fargate, RDS MariaDB, CloudWatch Logs, Dashboard y Alarma CPU > 80%).
- Se subió el repositorio a GitHub (`Libardo123/dolibarr-iac-aws`) y el pipeline de **GitHub Actions** pasó en verde ✅ (`26s`).
- Imágenes de referencia: `media_1795834638211_0a649ef0.png`, `media_1795834735421_f1b32d8a.png`.

## Paso 7: Diagnóstico y corrección de conexión Dolibarr ↔ RDS
- Error inicial: HTTP `202` / `Failed to connect` en `dolibarr/dolibarr:latest` (PHP 8.5).
- Correcciones progresivas sin destruir la BD: se añadió `DOLI_INSTALL_AUTO=1`, `DOLI_DB_TYPE=mysqli`, `DOLI_DB_HOST_PORT=3306`, regla de VPC en `network.tf` y se fijó la imagen estable `dolibarr/dolibarr:19.0.3`.
- Imágenes de referencia: `media_1795837611774_7f2be9e2.jpg`, `media_1795837873913_95c852da.jpg`.
