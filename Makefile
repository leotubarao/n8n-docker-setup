.PHONY: help build up down restart logs logs-n8n logs-postgres logs-redis clean rebuild status shell shell-postgres shell-redis

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

build: ## Build the Docker images
	docker compose build

up: ## Start all services
	docker compose up -d

down: ## Stop all services
	docker compose down

restart: ## Restart all services
	docker compose restart

logs: ## Show logs from all services
	docker compose logs -f

logs-n8n: ## Show logs from n8n service
	docker compose logs -f n8n

logs-postgres: ## Show logs from PostgreSQL service
	docker compose logs -f postgres

logs-redis: ## Show logs from Redis service
	docker compose logs -f redis

clean: ## Stop services and remove volumes
	docker compose down -v

rebuild: ## Rebuild and restart all services
	docker compose down
	docker compose build --no-cache
	docker compose up -d

status: ## Show status of all services
	docker compose ps

shell: ## Open shell in n8n container
	docker compose exec n8n sh

shell-postgres: ## Open PostgreSQL shell
	docker compose exec postgres psql -U $(shell grep DB_POSTGRESDB_USER .env | cut -d '=' -f2) -d $(shell grep DB_POSTGRESDB_DATABASE .env | cut -d '=' -f2)

shell-redis: ## Open Redis CLI
	docker compose exec redis redis-cli -a $(shell grep REDIS_PASSWORD .env | cut -d '=' -f2)

backup-db: ## Backup PostgreSQL database
	@mkdir -p backups
	docker compose exec postgres pg_dump -U $(shell grep DB_POSTGRESDB_USER .env | cut -d '=' -f2) $(shell grep DB_POSTGRESDB_DATABASE .env | cut -d '=' -f2) > backups/n8n_backup_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "Database backup created in backups/"

restore-db: ## Restore PostgreSQL database (usage: make restore-db FILE=backups/file.sql)
	@if [ -z "$(FILE)" ]; then echo "Error: Please specify FILE=path/to/backup.sql"; exit 1; fi
	docker compose exec -T postgres psql -U $(shell grep DB_POSTGRESDB_USER .env | cut -d '=' -f2) $(shell grep DB_POSTGRESDB_DATABASE .env | cut -d '=' -f2) < $(FILE)
	@echo "Database restored from $(FILE)"

update: ## Update to latest n8n version
	docker compose down
	docker compose build --no-cache
	docker compose up -d

fix-permissions: ## Fix .n8n directory permissions
	sudo chown -R 1000:1000 .n8n
	sudo chmod 700 .n8n

validate: ## Validate docker-compose.yml configuration
	docker compose config

init: ## Initialize environment from .env.example
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo ".env file created from .env.example"; \
		echo "Please edit .env and configure your environment variables"; \
	else \
		echo ".env file already exists"; \
	fi
