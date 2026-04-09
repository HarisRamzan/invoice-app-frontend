#!/bin/bash

# Deploy Invoice App Frontend using Docker

set -e

echo "🚀 Deploying Invoice App Frontend..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Check if Docker is installed and running
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

if ! docker info &> /dev/null; then
    print_error "Docker is not running. Please start Docker first."
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    if ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not available. Please install Docker Compose."
        exit 1
    fi
    COMPOSE_CMD="docker compose"
else
    COMPOSE_CMD="docker-compose"
fi

# Navigate to the script directory
cd "$(dirname "$0")"

# Check if .env.docker exists and create .env.docker.local if needed
if [ ! -f ".env.docker.local" ]; then
    if [ -f ".env.docker" ]; then
        print_warning ".env.docker.local not found. Creating from .env.docker..."
        cp .env.docker .env.docker.local
        print_warning "Please edit .env.docker.local with your configuration."
    else
        print_error ".env.docker file not found!"
        exit 1
    fi
fi

# Function to show service status
show_status() {
    print_info "Service Status:"
    $COMPOSE_CMD ps
    echo ""
    print_info "Service Health:"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

# Function to show URLs
show_urls() {
    echo ""
    print_status "✅ Application deployed successfully!"
    print_info "Application URLs:"
    echo "  Frontend: http://localhost:3001"
    echo "  Backend:  http://localhost:8080"
    echo "  Database: postgresql://admin:password@localhost:5432/invoiceapp"
    echo "  Redis:    redis://localhost:6379"
    echo ""
    print_info "Useful commands:"
    echo "  make logs      - View logs"
    echo "  make status    - Check status"
    echo "  make stop      - Stop services"
    echo "  make shell-frontend - Open frontend shell"
}

# Build and deploy options
case "${1:-deploy}" in
    "build")
        print_status "Building Docker images..."
        $COMPOSE_CMD build --no-cache
        print_status "✅ Docker images built successfully!"
        ;;
    
    "dev")
        print_status "Starting development environment..."
        if command -v make &> /dev/null; then
            make dev
        else
            $COMPOSE_CMD -f docker-compose.dev.yml up --build
        fi
        ;;
    
    "dev-bg"|"dev-detached")
        print_status "Starting development environment in background..."
        if command -v make &> /dev/null; then
            make dev-detached
        else
            $COMPOSE_CMD -f docker-compose.dev.yml up --build -d
        fi
        show_urls
        ;;
    
    "deploy"|"prod")
        print_status "Deploying production environment..."
        
        # Source environment variables
        if [ -f ".env.docker.local" ]; then
            export $(grep -v '^#' .env.docker.local | xargs)
        fi
        
        # Stop existing services
        print_status "Stopping existing services..."
        $COMPOSE_CMD down 2>/dev/null || true
        
        # Build and start services
        print_status "Building and starting services..."
        $COMPOSE_CMD up --build -d
        
        # Wait for services to be healthy
        print_status "Waiting for services to be ready..."
        sleep 10
        
        # Check if services are running
        if $COMPOSE_CMD ps | grep -q "Up"; then
            show_urls
            show_status
        else
            print_error "Some services failed to start. Check logs with: make logs"
            $COMPOSE_CMD logs
            exit 1
        fi
        ;;
    
    "stop")
        print_status "Stopping all services..."
        $COMPOSE_CMD down
        $COMPOSE_CMD -f docker-compose.dev.yml down 2>/dev/null || true
        print_status "✅ Services stopped!"
        ;;
    
    "restart")
        print_status "Restarting services..."
        $COMPOSE_CMD restart
        show_urls
        ;;
    
    "logs")
        print_status "Showing logs..."
        $COMPOSE_CMD logs -f
        ;;
    
    "status")
        show_status
        ;;
    
    "clean")
        print_warning "Cleaning up Docker resources..."
        $COMPOSE_CMD down -v --remove-orphans
        $COMPOSE_CMD -f docker-compose.dev.yml down -v --remove-orphans 2>/dev/null || true
        docker system prune -f
        print_status "✅ Cleanup completed!"
        ;;
    
    "health")
        print_status "Checking service health..."
        if command -v make &> /dev/null; then
            make health
        else
            echo "Frontend health:"
            curl -f http://localhost:3001/ >/dev/null 2>&1 && echo "✅ Frontend is healthy" || echo "❌ Frontend is unhealthy"
            echo "Backend health:"
            curl -f http://localhost:8080/health >/dev/null 2>&1 && echo "✅ Backend is healthy" || echo "❌ Backend is unhealthy"
        fi
        ;;
    
    "shell")
        if [ -n "$2" ]; then
            print_status "Opening shell in $2 container..."
            $COMPOSE_CMD exec "$2" sh
        else
            print_status "Opening shell in frontend container..."
            $COMPOSE_CMD exec frontend sh
        fi
        ;;
    
    *)
        echo "Usage: $0 {build|dev|dev-bg|deploy|prod|stop|restart|logs|status|clean|health|shell [service]}"
        echo ""
        echo "Commands:"
        echo "  build     - Build Docker images only"
        echo "  dev       - Start development server (foreground)"
        echo "  dev-bg    - Start development server (background)"
        echo "  deploy    - Deploy production environment (default)"
        echo "  prod      - Same as deploy"
        echo "  stop      - Stop all services"
        echo "  restart   - Restart all services"
        echo "  logs      - Show container logs"
        echo "  status    - Show service status"
        echo "  clean     - Clean up containers and volumes"
        echo "  health    - Check service health"
        echo "  shell     - Open shell in container (default: frontend)"
        echo ""
        echo "Examples:"
        echo "  $0 dev              # Start development environment"
        echo "  $0 deploy           # Deploy to production"
        echo "  $0 shell backend    # Open shell in backend container"
        exit 1
        ;;
esac