.PHONY: help up down build logs shell-api shell-db migrate seed test lint

help: ## Muestra esta ayuda
	@grep -E '^[a-zA-Z_-]+:.*?##' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?##"}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

up: ## Levanta todos los servicios
	docker-compose up -d

down: ## Baja todos los servicios
	docker-compose down

build: ## Reconstruye las imágenes
	docker-compose build

logs: ## Ver logs en tiempo real
	docker-compose logs -f api worker

shell-api: ## Shell en el contenedor de la API
	docker-compose exec api bash

shell-db: ## Shell en PostgreSQL
	docker-compose exec db psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}

migrate: ## Ejecutar migraciones de Alembic
	docker-compose exec api alembic upgrade head

seed: ## Cargar datos de prueba
	docker-compose exec db psql -U $${POSTGRES_USER} -d $${POSTGRES_DB} -f /docker-entrypoint-initdb.d/02_seed.sql

test-backend: ## Ejecutar tests del backend
	docker-compose exec api pytest tests/ -v

test-frontend: ## Ejecutar tests del frontend
	docker-compose exec frontend npm run test

lint-backend: ## Lint del backend
	docker-compose exec api ruff check app/

restart-api: ## Reiniciar solo la API
	docker-compose restart api

status: ## Estado de los contenedores
	docker-compose ps
