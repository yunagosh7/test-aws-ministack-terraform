# AWS Event-Driven Architecture (local)

API en Node.js/TypeScript que publica órdenes en SNS, que se distribuyen a dos colas SQS (DynamoDB y S3). Toda la infraestructura se define con Terraform y se emula en local con Ministack (compatible con LocalStack).

```
API (Express) → SNS orders-topic → SQS dynamo-worker-queue → Lambda → DynamoDB
                                 → SQS s3-worker-queue     → Lambda → S3
```

## Requisitos

- Docker y Docker Compose
- Terraform >= 1.x
- Node.js 22 (solo si quieres compilar o correr la API fuera de Docker)
- `make` y `curl`
- AWS CLI (opcional, para inspeccionar recursos)

## Configuración inicial

Crea `terraform/terraform.tfvars` (está en `.gitignore`, no se sube):

```hcl
api_secret_key = "cualquier-valor"
aws_access_key = "test"
aws_secret_key = "test"
```

Con el emulador, las credenciales pueden ser cualquier string.

## Levantar el proyecto

### Con make

```bash
make up      # emulador + terraform apply + API
make down    # baja los contenedores y hace terraform destroy
```

### Paso a paso

```bash
# 1. Emulador y Redis
docker compose up -d ministack redis

# 2. Infraestructura
cd terraform
terraform init
terraform validate
terraform plan
terraform apply

# 3. API, inyectando el ARN del topic
ORDERS_TOPIC_ARN=$(terraform output -raw orders_topic_arn) \
  docker compose up -d --build api
```

La API queda en `http://localhost:3000`.

## Probar

```bash
# Health simple
curl http://localhost:3000/

# Publicar una orden
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"items":[{"item":"Keyboard","price":400,"amount":1},{"item":"Display","price":250,"amount":1}]}'
```

Una respuesta correcta devuelve un `MessageId` de SNS. Para comprobar que llegó a las colas:

```bash
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-west-1

aws --endpoint-url=http://localhost:4566 sqs list-queues
aws --endpoint-url=http://localhost:4566 sqs receive-message \
  --queue-url http://localhost:4566/000000000000/dynamo-worker-queue
```

## Documentación

Diagramas y notas en [docs/](docs/README.md). Permisos IAM: [docs/mermaid/iam.md](docs/mermaid/iam.md).

## Estructura

| Ruta | Contenido |
|---|---|
| `api/` | API Express + TypeScript y su Dockerfile |
| `docs/` | Documentación y diagramas |
| `dynamo-worker/` | Worker de DynamoDB (en desarrollo) |
| `terraform/` | `main.tf` (recursos), `iam.tf` (roles y policies), `provider.tf`, `variables.tf`, `outputs.tf` |
| `docker-compose.yml` | API, Ministack y Redis |
| `Makefile` | Atajos `up` y `down` |

## Estado actual

Implementado: S3, SNS, dos colas SQS, tabla DynamoDB, ECR, build y push de la imagen, API con `POST /orders`.

Pendiente:
- Suscripciones SNS → SQS y Queue Policies.
- Lambdas de los workers y su event source mapping.
- Rol IAM del worker de S3.
- ECS (cluster, task definition y service).

Problemas conocidos que pueden hacer fallar `make up`:
- `terraform/iam.tf` referencia recursos que no existen (`aws_sns_topic.orders`, etc.); `terraform validate` falla hasta corregirlo.
- Nombre de la variable del topic inconsistente: la API lee `ORDERS_TOPIC_ARN`, mientras que el `.env` generado y `docker-compose.yml` usan `TOPIC_ARN`.
- El archivo se llama `api/DOCKERFILE` pero compose y Terraform piden `Dockerfile`; en Linux fallará.

## Troubleshooting

- **`make up` se queda esperando:** el chequeo de salud usa `/_localstack/health`; verifica que Ministack responda ahí o ajusta la URL en el `Makefile`.
- **La API devuelve error al publicar:** revisa los logs con `docker compose logs api` y confirma que el ARN del topic llega a la variable que la API lee.
- **Empezar de cero:** `make down`, y si quedó estado sucio, borra `terraform/terraform.tfstate*` con el emulador apagado.
