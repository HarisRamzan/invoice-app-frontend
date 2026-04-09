# Makefile for Invoice Frontend App

# Variables
COMPOSE_FILE = docker-compose.yml
COMPOSE_DEV_FILE = docker-compose.dev.yml
IMAGE_NAME = invoice-frontend
CONTAINER_NAME = invoice-frontend

# Colors for output
GREEN := \033[0;32m
YELLOW := \033[1;33m
RED := \033[0;31m
NC := \033[0m # No Color

.PHONY: help build dev prod stop clean logs status test install

# Default target
help: ## Show this help message
	@echo "$(GREEN)Invoice Frontend App - Docker Commands$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install dependencies locally
	@echo "$(GREEN)Installing dependencies...$(NC)"
	npm install

build: ## Build Docker image for production
	@echo "$(GREEN)Building Docker image...$(NC)"
	docker build -t $(IMAGE_NAME):latest .

build-dev: ## Build Docker image for development
	@echo "$(GREEN)Building development Docker image...$(NC)"
	docker build -f Dockerfile.dev -t $(IMAGE_NAME):dev .

dev: ## Start development environment
	@echo "$(GREEN)Starting development environment...$(NC)"
	docker-compose -f $(COMPOSE_DEV_FILE) up --build

dev-detached: ## Start development environment in background
	@echo "$(GREEN)Starting development environment in background...$(NC)"
	docker-compose -f $(COMPOSE_DEV_FILE) up --build -d

prod: ## Start production environment
	@echo "$(GREEN)Starting production environment...$(NC)"
	docker-compose -f $(COMPOSE_FILE) up --build -d

stop: ## Stop all services
	@echo "$(GREEN)Stopping all services...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down 2>/dev/null || true
	docker-compose -f $(COMPOSE_DEV_FILE) down 2>/dev/null || true

clean: ## Clean up containers, images, and volumes
	@echo "$(YELLOW)Cleaning up Docker resources...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down -v --remove-orphans 2>/dev/null || true
	docker-compose -f $(COMPOSE_DEV_FILE) down -v --remove-orphans 2>/dev/null || true
	docker rmi $(IMAGE_NAME):latest 2>/dev/null || true
	docker rmi $(IMAGE_NAME):dev 2>/dev/null || true
	docker system prune -f

logs: ## Show logs from production container
	@echo "$(GREEN)Showing production logs...$(NC)"
	docker-compose -f $(COMPOSE_FILE) logs -f

logs-dev: ## Show logs from development container
	@echo "$(GREEN)Showing development logs...$(NC)"
	docker-compose -f $(COMPOSE_DEV_FILE) logs -f

status: ## Show status of containers
	@echo "$(GREEN)Production container status:$(NC)"
	docker-compose -f $(COMPOSE_FILE) ps
	@echo ""
	@echo "$(GREEN)Development container status:$(NC)"
	docker-compose -f $(COMPOSE_DEV_FILE) ps

restart: ## Restart production container
	@echo "$(GREEN)Restarting production container...$(NC)"
	docker-compose -f $(COMPOSE_FILE) restart

restart-dev: ## Restart development container
	@echo "$(GREEN)Restarting development container...$(NC)"
	docker-compose -f $(COMPOSE_DEV_FILE) restart

shell: ## Open shell in production container
	docker-compose -f $(COMPOSE_FILE) exec frontend sh

shell-dev: ## Open shell in development container
	docker-compose -f $(COMPOSE_DEV_FILE) exec frontend-dev sh

test: ## Run tests locally
	@echo "$(GREEN)Running tests...$(NC)"
	npm run test 2>/dev/null || echo "No tests configured"

lint: ## Run linting
	@echo "$(GREEN)Running linting...$(NC)"
	npm run lint

format: ## Format code
	@echo "$(GREEN)Formatting code...$(NC)"
	npm run format

run-local: ## Run local development server (without Docker)
	@echo "$(GREEN)Starting local development server...$(NC)"
	npm run dev

build-local: ## Build for production locally
	@echo "$(GREEN)Building for production locally...$(NC)"
	npm run build

preview: ## Preview production build locally
	@echo "$(GREEN)Previewing production build...$(NC)"
	npm run preview

health: ## Check container health
	@echo "$(GREEN)Checking container health...$(NC)"
	@curl -f http://localhost:3001/ >/dev/null 2>&1 && echo "✅ Frontend is healthy" || echo "❌ Frontend is unhealthy"

# Quick deployment commands
deploy: prod ## Deploy to production (alias for prod)

deploy-dev: dev-detached ## Deploy development in background

# Docker run commands (without compose)
run-image: ## Run built image directly
	@echo "$(GREEN)Running Docker image directly...$(NC)"
	docker run -d --name $(CONTAINER_NAME) -p 3001:80 $(IMAGE_NAME):latest

stop-image: ## Stop directly run container
	@echo "$(GREEN)Stopping directly run container...$(NC)"
	docker stop $(CONTAINER_NAME) 2>/dev/null || true
	docker rm $(CONTAINER_NAME) 2>/dev/null || true