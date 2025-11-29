.PHONY: help install dev test coverage lint format clean docker-up docker-down docker-logs docker-rebuild migrate migrate-create migrate-upgrade migrate-downgrade db-shell redis-shell run run-prod health check-env seed backup restore

# Default target
.DEFAULT_GOAL := help

# Variables
PYTHON := uv run python
PYTEST := uv run pytest
UVICORN := uv run uvicorn
ALEMBIC := uv run alembic
DOCKER_COMPOSE := docker-compose

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

##@ Help

help: ## Display this help message
	@echo "$(BLUE)FastAPI Project - Available Commands$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make $(GREEN)<target>$(NC)\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2 } /^##@/ { printf "\n$(YELLOW)%s$(NC)\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Development Setup

install: ## Install dependencies
	@echo "$(BLUE)Installing dependencies...$(NC)"
	uv sync

install-dev: ## Install dependencies including dev tools
	@echo "$(BLUE)Installing dependencies with dev tools...$(NC)"
	uv sync --all-extras

check-env: ## Check if .env file exists
	@if [ ! -f .env ]; then \
		echo "$(RED)Error: .env file not found!$(NC)"; \
		echo "$(YELLOW)Please create .env from .env.example:$(NC)"; \
		echo "  cp .env.example .env"; \
		exit 1; \
	fi
	@echo "$(GREEN)✓ .env file found$(NC)"

setup: install check-env ## Initial project setup
	@echo "$(BLUE)Setting up project...$(NC)"
	@echo "$(GREEN)✓ Project setup complete!$(NC)"
	@echo "$(YELLOW)Next steps:$(NC)"
	@echo "  1. Edit .env with your configuration"
	@echo "  2. Run 'make docker-up' to start services"
	@echo "  3. Run 'make migrate-upgrade' to apply migrations"
	@echo "  4. Run 'make run' to start the application"

##@ Running Services

run: check-env ## Run application locally with hot reload
	@echo "$(BLUE)Starting FastAPI application...$(NC)"
	$(UVICORN) main:app --host 0.0.0.0 --port 8000 --reload

run-prod: check-env ## Run application in production mode
	@echo "$(BLUE)Starting FastAPI application (production)...$(NC)"
	$(UVICORN) main:app --host 0.0.0.0 --port 8000 --workers 4

run-gunicorn: check-env ## Run with Gunicorn (production)
	@echo "$(BLUE)Starting with Gunicorn...$(NC)"
	uv run gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000

##@ Docker Commands

docker-up: ## Start all Docker services
	@echo "$(BLUE)Starting Docker services...$(NC)"
	$(DOCKER_COMPOSE) up -d
	@echo "$(GREEN)✓ Docker services started$(NC)"
	@echo "$(YELLOW)Run 'make docker-logs' to view logs$(NC)"

docker-down: ## Stop all Docker services
	@echo "$(BLUE)Stopping Docker services...$(NC)"
	$(DOCKER_COMPOSE) down
	@echo "$(GREEN)✓ Docker services stopped$(NC)"

docker-restart: docker-down docker-up ## Restart Docker services

docker-logs: ## View Docker logs
	$(DOCKER_COMPOSE) logs -f

docker-logs-app: ## View application logs only
	$(DOCKER_COMPOSE) logs -f app

docker-ps: ## List running containers
	$(DOCKER_COMPOSE) ps

docker-rebuild: ## Rebuild Docker images
	@echo "$(BLUE)Rebuilding Docker images...$(NC)"
	$(DOCKER_COMPOSE) build --no-cache
	@echo "$(GREEN)✓ Docker images rebuilt$(NC)"

docker-clean: docker-down ## Clean Docker volumes and images
	@echo "$(RED)Cleaning Docker volumes...$(NC)"
	$(DOCKER_COMPOSE) down -v
	docker system prune -f
	@echo "$(GREEN)✓ Docker cleaned$(NC)"

##@ Database Management

migrate-create: ## Create new migration (usage: make migrate-create MSG="your message")
	@if [ -z "$(MSG)" ]; then \
		echo "$(RED)Error: MSG is required$(NC)"; \
		echo "Usage: make migrate-create MSG=\"your message\""; \
		exit 1; \
	fi
	@echo "$(BLUE)Creating migration: $(MSG)$(NC)"
	$(ALEMBIC) revision --autogenerate -m "$(MSG)"

migrate-upgrade: ## Apply all migrations
	@echo "$(BLUE)Applying migrations...$(NC)"
	$(ALEMBIC) upgrade head
	@echo "$(GREEN)✓ Migrations applied$(NC)"

migrate-downgrade: ## Rollback last migration
	@echo "$(YELLOW)Rolling back last migration...$(NC)"
	$(ALEMBIC) downgrade -1
	@echo "$(GREEN)✓ Migration rolled back$(NC)"

migrate-history: ## Show migration history
	$(ALEMBIC) history

migrate-current: ## Show current migration
	$(ALEMBIC) current

db-shell: ## Connect to PostgreSQL database
	@echo "$(BLUE)Connecting to database...$(NC)"
	$(DOCKER_COMPOSE) exec db psql -U postgres -d fastapi_db

db-shell-local: check-env ## Connect to local database
	@DB_URL=$$(grep DATABASE_URL .env | cut -d '=' -f2-); \
	psql "$$DB_URL"

redis-shell: ## Connect to Redis
	@echo "$(BLUE)Connecting to Redis...$(NC)"
	$(DOCKER_COMPOSE) exec redis redis-cli

##@ Testing

test: ## Run all tests
	@echo "$(BLUE)Running tests...$(NC)"
	$(PYTEST)

test-watch: ## Run tests in watch mode
	@echo "$(BLUE)Running tests in watch mode...$(NC)"
	$(PYTEST) -f

test-v: ## Run tests with verbose output
	@echo "$(BLUE)Running tests (verbose)...$(NC)"
	$(PYTEST) -v

test-vv: ## Run tests with very verbose output
	@echo "$(BLUE)Running tests (very verbose)...$(NC)"
	$(PYTEST) -vv

test-file: ## Run specific test file (usage: make test-file FILE=tests/test_users.py)
	@if [ -z "$(FILE)" ]; then \
		echo "$(RED)Error: FILE is required$(NC)"; \
		echo "Usage: make test-file FILE=tests/test_users.py"; \
		exit 1; \
	fi
	@echo "$(BLUE)Running tests in $(FILE)...$(NC)"
	$(PYTEST) $(FILE)

test-mark: ## Run tests with specific marker (usage: make test-mark MARK=slow)
	@if [ -z "$(MARK)" ]; then \
		echo "$(RED)Error: MARK is required$(NC)"; \
		echo "Usage: make test-mark MARK=slow"; \
		exit 1; \
	fi
	@echo "$(BLUE)Running tests with marker: $(MARK)$(NC)"
	$(PYTEST) -m $(MARK)

coverage: ## Run tests with coverage report
	@echo "$(BLUE)Running tests with coverage...$(NC)"
	$(PYTEST) --cov=app --cov-report=html --cov-report=term-missing
	@echo "$(GREEN)✓ Coverage report generated in htmlcov/index.html$(NC)"

coverage-open: coverage ## Run coverage and open report in browser
	@echo "$(BLUE)Opening coverage report...$(NC)"
	open htmlcov/index.html || xdg-open htmlcov/index.html || start htmlcov/index.html

##@ Code Quality

lint: ## Run linting checks
	@echo "$(BLUE)Running linting...$(NC)"
	@command -v ruff >/dev/null 2>&1 || { echo "$(YELLOW)Installing ruff...$(NC)"; uv pip install ruff; }
	uv run ruff check app tests

lint-fix: ## Fix linting issues automatically
	@echo "$(BLUE)Fixing linting issues...$(NC)"
	@command -v ruff >/dev/null 2>&1 || { echo "$(YELLOW)Installing ruff...$(NC)"; uv pip install ruff; }
	uv run ruff check --fix app tests

format: ## Format code with black/ruff
	@echo "$(BLUE)Formatting code...$(NC)"
	@command -v ruff >/dev/null 2>&1 || { echo "$(YELLOW)Installing ruff...$(NC)"; uv pip install ruff; }
	uv run ruff format app tests

format-check: ## Check code formatting
	@echo "$(BLUE)Checking code formatting...$(NC)"
	@command -v ruff >/dev/null 2>&1 || { echo "$(YELLOW)Installing ruff...$(NC)"; uv pip install ruff; }
	uv run ruff format --check app tests

type-check: ## Run type checking with mypy
	@echo "$(BLUE)Running type checks...$(NC)"
	@command -v mypy >/dev/null 2>&1 || { echo "$(YELLOW)Installing mypy...$(NC)"; uv pip install mypy; }
	uv run mypy app

quality: lint format-check type-check ## Run all code quality checks

##@ Health Checks

health: ## Check application health
	@echo "$(BLUE)Checking application health...$(NC)"
	@curl -s http://localhost:8000/health | python -m json.tool || echo "$(RED)Application not running$(NC)"

health-ready: ## Check application readiness
	@echo "$(BLUE)Checking application readiness...$(NC)"
	@curl -s http://localhost:8000/health/ready | python -m json.tool || echo "$(RED)Application not ready$(NC)"

health-live: ## Check application liveness
	@echo "$(BLUE)Checking application liveness...$(NC)"
	@curl -s http://localhost:8000/health/live | python -m json.tool || echo "$(RED)Application not responding$(NC)"

api-info: ## Get API information
	@echo "$(BLUE)Fetching API information...$(NC)"
	@curl -s http://localhost:8000/ | python -m json.tool || echo "$(RED)Application not running$(NC)"

##@ Database Utilities

seed: ## Seed database with test data
	@echo "$(BLUE)Seeding database...$(NC)"
	$(PYTHON) -m app.scripts.seed_db
	@echo "$(GREEN)✓ Database seeded$(NC)"

backup: ## Backup database
	@echo "$(BLUE)Creating database backup...$(NC)"
	@mkdir -p backups
	@TIMESTAMP=$$(date +%Y%m%d_%H%M%S); \
	$(DOCKER_COMPOSE) exec -T db pg_dump -U postgres fastapi_db > backups/backup_$$TIMESTAMP.sql
	@echo "$(GREEN)✓ Backup created: backups/backup_$$TIMESTAMP.sql$(NC)"

restore: ## Restore database from backup (usage: make restore FILE=backups/backup_20231129_120000.sql)
	@if [ -z "$(FILE)" ]; then \
		echo "$(RED)Error: FILE is required$(NC)"; \
		echo "Usage: make restore FILE=backups/backup_20231129_120000.sql"; \
		exit 1; \
	fi
	@echo "$(YELLOW)Restoring database from $(FILE)...$(NC)"
	@cat $(FILE) | $(DOCKER_COMPOSE) exec -T db psql -U postgres fastapi_db
	@echo "$(GREEN)✓ Database restored$(NC)"

db-reset: ## Reset database (WARNING: destroys all data)
	@echo "$(RED)⚠️  WARNING: This will destroy all data!$(NC)"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		echo "$(BLUE)Resetting database...$(NC)"; \
		$(DOCKER_COMPOSE) exec db psql -U postgres -c "DROP DATABASE IF EXISTS fastapi_db;"; \
		$(DOCKER_COMPOSE) exec db psql -U postgres -c "CREATE DATABASE fastapi_db;"; \
		make migrate-upgrade; \
		echo "$(GREEN)✓ Database reset complete$(NC)"; \
	else \
		echo "$(YELLOW)Cancelled$(NC)"; \
	fi

##@ Cleanup

clean: ## Clean Python cache and build artifacts
	@echo "$(BLUE)Cleaning cache files...$(NC)"
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	find . -type f -name "*.coverage" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name "htmlcov" -exec rm -rf {} + 2>/dev/null || true
	@echo "$(GREEN)✓ Cache cleaned$(NC)"

clean-all: clean docker-clean ## Clean everything including Docker

##@ Documentation

docs-serve: ## Serve API documentation
	@echo "$(BLUE)API documentation available at:$(NC)"
	@echo "  Swagger UI: $(GREEN)http://localhost:8000/docs$(NC)"
	@echo "  ReDoc:      $(GREEN)http://localhost:8000/redoc$(NC)"

##@ Utilities

shell: ## Open Python shell with app context
	@echo "$(BLUE)Opening Python shell...$(NC)"
	$(PYTHON) -i -c "from app.core.database import SessionLocal; from app.models import *; db = SessionLocal()"

create-secret: ## Generate a secure secret key
	@echo "$(GREEN)Generated SECRET_KEY:$(NC)"
	@openssl rand -hex 32

env-example: ## Create .env from .env.example
	@if [ -f .env ]; then \
		echo "$(YELLOW).env already exists. Backup first? [y/N]$(NC)"; \
		read -r response; \
		if [ "$$response" = "y" ] || [ "$$response" = "Y" ]; then \
			cp .env .env.backup.$$(date +%Y%m%d_%H%M%S); \
			echo "$(GREEN)Backup created$(NC)"; \
		fi; \
	fi
	@cp .env.example .env
	@echo "$(GREEN).env created from .env.example$(NC)"
	@echo "$(YELLOW)Don't forget to update the values!$(NC)"

logs: ## View application logs (local)
	@echo "$(BLUE)Viewing logs...$(NC)"
	tail -f logs/app.log 2>/dev/null || echo "$(YELLOW)No log file found$(NC)"

ps: ## Show running processes
	@echo "$(BLUE)Running processes:$(NC)"
	@ps aux | grep -E 'uvicorn|gunicorn|python' | grep -v grep || echo "$(YELLOW)No processes found$(NC)"

ports: ## Check if ports are available
	@echo "$(BLUE)Checking ports...$(NC)"
	@echo "Port 8000 (FastAPI):"
	@lsof -i :8000 || echo "  $(GREEN)✓ Available$(NC)"
	@echo "Port 5432 (PostgreSQL):"
	@lsof -i :5432 || echo "  $(GREEN)✓ Available$(NC)"
	@echo "Port 6379 (Redis):"
	@lsof -i :6379 || echo "  $(GREEN)✓ Available$(NC)"

##@ Quick Start

quick-start: setup docker-up migrate-upgrade ## Quick start for new developers
	@echo ""
	@echo "$(GREEN)========================================$(NC)"
	@echo "$(GREEN)   🚀 Quick Start Complete!$(NC)"
	@echo "$(GREEN)========================================$(NC)"
	@echo ""
	@echo "$(BLUE)Services running:$(NC)"
	@make docker-ps
	@echo ""
	@echo "$(YELLOW)Next steps:$(NC)"
	@echo "  1. Run 'make run' to start the application"
	@echo "  2. Visit http://localhost:8000/docs for API docs"
	@echo "  3. Run 'make test' to run tests"
	@echo "  4. Run 'make help' to see all available commands"
	@echo ""

dev-setup: install-dev docker-up migrate-upgrade seed ## Full development environment setup
	@echo "$(GREEN)✓ Development environment ready!$(NC)"

##@ Production

prod-check: quality test ## Run all pre-production checks
	@echo "$(GREEN)✓ All checks passed$(NC)"
	@echo "$(YELLOW)Ready for production deployment$(NC)"

build: ## Build production Docker image
	@echo "$(BLUE)Building production image...$(NC)"
	docker build -t first-fastapi:latest .
	@echo "$(GREEN)✓ Production image built$(NC)"

deploy-check: prod-check ## Pre-deployment checklist
	@echo "$(BLUE)Running deployment checks...$(NC)"
	@echo "  [ ] Environment variables configured?"
	@echo "  [ ] Database migrations ready?"
	@echo "  [ ] Secret key changed?"
	@echo "  [ ] Debug mode disabled?"
	@echo "  [ ] CORS origins configured?"
	@echo "  [ ] SSL/TLS configured?"
	@echo "  [ ] Backup strategy in place?"
	@echo "  [ ] Monitoring configured?"

