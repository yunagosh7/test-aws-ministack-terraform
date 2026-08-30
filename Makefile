.PHONY: up down clean

up:
	@echo "1. Levantando infraestructura base (Ministack + Redis)..."
	docker compose up -d ministack redis
	@echo "2. Esperando a que Ministack responda..."
	@until curl -s http://localhost:4566/_localstack/health | grep -q '"sns": "available"\|"running"'; do sleep 1; done
	@echo "3. Aplicando Terraform..."
	cd terraform && terraform init && terraform apply -auto-approve
	@echo "4. Desplegando API con el ARN inyectado..."
	ORDERS_TOPIC_ARN=$$(cd terraform && terraform output -raw orders_topic_arn) docker compose up -d --build api

down:
	docker compose down
	cd terraform && terraform destroy -auto-approve