# Permisos IAM

Quién puede hacer qué sobre qué en el proyecto. El diagrama es la fuente: se edita el bloque Mermaid de abajo y GitHub lo vuelve a dibujar.

```mermaid
flowchart LR
    API["API<br/>(ECS task)"]
    LD["Lambda<br/>dynamo worker"]
    LS["Lambda<br/>S3 worker"]

    APIR{{"api-role"}}
    DR{{"dynamo-worker-role"}}
    SR{{"s3-worker-role"}}

    SNS(["SNS<br/>orders-topic"])
    QD[["SQS<br/>dynamo-worker-queue"]]
    QS[["SQS<br/>s3-worker-queue"]]
    DDB[("DynamoDB<br/>OrdersTable")]
    S3[("S3<br/>app-bucket")]

    API -->|asume| APIR
    LD -->|asume| DR
    LS -->|asume| SR

    APIR ==>|"sns:Publish"| SNS
    DR ==>|"sqs:ReceiveMessage<br/>sqs:DeleteMessage<br/>sqs:GetQueueAttributes"| QD
    DR ==>|"dynamodb:PutItem"| DDB
    SR ==>|"sqs:ReceiveMessage<br/>sqs:DeleteMessage<br/>sqs:GetQueueAttributes"| QS
    SR ==>|"s3:PutObject (bucket/*)"| S3

    SNS -.->|"sqs:SendMessage<br/>(SourceArn = topic)"| QD
    SNS -.->|"sqs:SendMessage<br/>(SourceArn = topic)"| QS

    linkStyle 0,1,2 stroke:#888,stroke-width:1px
    linkStyle 3,4,5,6,7 stroke:#2563eb,stroke-width:2px
    linkStyle 8,9 stroke:#ea580c,stroke-width:2px
```

## Cómo leerlo

- **Línea gruesa azul**: identity-based policy, adjunta a un rol (`terraform/iam.tf`). Dice "este rol puede...".
- **Línea punteada naranja**: resource-based policy, adjunta a la cola (Queue Policy). Dice "SNS puede escribir en mí".
- **Línea fina gris**: quién asume qué rol (trust policy).

## Identity-based vs resource-based

| | Identity-based | Resource-based |
|---|---|---|
| Se adjunta a | un rol | un recurso (cola) |
| Terraform | `aws_iam_role_policy` | `aws_sqs_queue_policy` |
| `Principal` | no lleva (lo da el rol) | sí lleva (`sns.amazonaws.com`) |
| Dice | "este rol puede hacer X sobre Y" | "este principal puede hacer X sobre mí" |

## Notas

- Cada acción va sobre el recurso que le corresponde, en statements separados (SQS por un lado, DynamoDB o S3 por otro).
- `s3:PutObject` actúa sobre objetos, por eso el recurso es `bucket/*` y no el bucket a secas.
- La condición `aws:SourceArn` en las Queue Policies evita que cualquier otro topic de SNS escriba en las colas.

## Pendiente

- Logs de CloudWatch para los workers (opcional hasta desplegar las Lambdas).
- Execution role de ECS, para bajar la imagen de ECR.
- Las Lambdas y la tarea de ECS todavía no existen en Terraform; el diagrama muestra el diseño objetivo.
