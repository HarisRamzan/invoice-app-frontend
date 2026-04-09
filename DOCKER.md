# Invoice App Frontend - Docker Setup

This document provides comprehensive instructions for running the Invoice App Frontend using Docker and Docker Compose.

## Prerequisites

- Docker (version 20.10 or higher)
- Docker Compose (version 2.0 or higher)
- Make (optional, for using Makefile commands)

## Quick Start

### 1. Environment Setup

Copy the Docker environment file and customize it:

```bash
cp .env.docker .env.docker.local
# Edit .env.docker.local with your specific configuration
```

### 2. Development Environment

Start the development environment with hot reloading:

```bash
# Using Make (recommended)
make dev

# Using Docker Compose directly
docker-compose -f docker-compose.dev.yml up --build
```

### 3. Production Environment

Start the production environment:

```bash
# Using Make (recommended)
make prod

# Using Docker Compose directly
docker-compose up --build -d
```

## Available Services

### Frontend
- **Port**: 3001
- **URL**: http://localhost:3001
- **Technology**: React + TypeScript + Vite
- **Nginx**: Production builds served with Nginx

### Backend
- **Port**: 8080  
- **URL**: http://localhost:8080
- **Technology**: Node.js (placeholder - replace with your backend)

### Database
- **Port**: 5432
- **Type**: PostgreSQL 15
- **Database**: invoiceapp
- **Username**: admin
- **Password**: password (change in production!)

### Redis (Optional)
- **Port**: 6379
- **Type**: Redis 7 Alpine
- **Usage**: Caching and session storage

## Docker Commands Reference

### Using Makefile (Recommended)

```bash
# Show all available commands
make help

# Development
make dev                    # Start development environment
make dev-detached          # Start development in background

# Production
make prod                  # Start production environment
make build                 # Build Docker images

# Management
make stop                  # Stop all services
make restart               # Restart all services
make clean                 # Clean up containers and images
make status                # Show service status

# Logs and Debugging
make logs                  # Show production logs
make logs-dev             # Show development logs
make shell-frontend       # Open shell in frontend container
make shell-backend        # Open shell in backend container
make shell-db             # Open PostgreSQL shell

# Development Tools
make install              # Install dependencies locally
make test                 # Run tests
make lint                 # Run linting
make format               # Format code
```

### Using Docker Compose Directly

```bash
# Development
docker-compose -f docker-compose.dev.yml up --build
docker-compose -f docker-compose.dev.yml up --build -d  # Background

# Production
docker-compose up --build
docker-compose up --build -d  # Background

# Stop services
docker-compose down
docker-compose -f docker-compose.dev.yml down

# View logs
docker-compose logs -f
docker-compose logs -f frontend  # Specific service

# Execute commands in containers
docker-compose exec frontend sh
docker-compose exec backend sh
docker-compose exec database psql -U admin -d invoiceapp
```

## File Structure

```
├── Dockerfile              # Production Dockerfile
├── Dockerfile.dev          # Development Dockerfile
├── docker-compose.yml      # Production compose file
├── docker-compose.dev.yml  # Development compose file
├── .dockerignore           # Docker ignore patterns
├── .env.docker            # Docker environment template
├── .env.docker.local      # Local Docker environment (gitignored)
├── Makefile               # Make commands for easier management
├── nginx.conf             # Nginx configuration
└── DOCKER.md             # This file
```

## Environment Variables

### Frontend Variables (VITE_*)
- `VITE_API_BASE_URL`: Backend API URL
- `VITE_APP_ENV`: Application environment (development/production)
- `VITE_GOOGLE_CLIENT_ID`: Google OAuth client ID
- `VITE_GOOGLE_REDIRECT_URI`: OAuth redirect URI

### Backend Variables
- `NODE_ENV`: Node.js environment
- `PORT`: Server port
- `JWT_SECRET`: JWT signing secret
- `CORS_ORIGIN`: Allowed CORS origins
- `DATABASE_URL`: PostgreSQL connection string

### Database Variables
- `POSTGRES_DB`: Database name
- `POSTGRES_USER`: Database username
- `POSTGRES_PASSWORD`: Database password

## Networking

All services communicate through the `invoice-network` Docker network:
- Frontend → Backend: `http://backend:8080`
- Backend → Database: `postgresql://admin:password@database:5432/invoiceapp`
- Backend → Redis: `redis://redis:6379`

## Volumes

### Production
- `postgres_data`: Persistent PostgreSQL data

### Development
- Source code is mounted as volumes for hot reloading
- `node_modules` are kept in anonymous volumes for performance

## Health Checks

All services include health checks:
- **Frontend**: HTTP check on port 80
- **Backend**: HTTP check on `/health` endpoint
- **Database**: PostgreSQL connection check
- **Redis**: Redis ping command

## Troubleshooting

### Port Conflicts
If ports are already in use, modify the port mappings in docker-compose files:
```yaml
ports:
  - "3002:80"  # Change 3001 to 3002
```

### Permission Issues (Linux/macOS)
```bash
sudo chown -R $USER:$USER node_modules
```

### Database Connection Issues
1. Ensure database service is running: `docker-compose ps`
2. Check database logs: `docker-compose logs database`
3. Verify connection string in environment variables

### Build Issues
1. Clean Docker cache: `make clean`
2. Rebuild images: `make build`
3. Check for disk space: `docker system df`

### Frontend Not Loading
1. Check if build completed successfully
2. Verify Nginx configuration
3. Check browser console for errors
4. Ensure backend API is accessible

## Production Considerations

### Security
- Change default database password
- Use strong JWT secret
- Configure proper CORS origins
- Enable HTTPS with proper certificates
- Use Docker secrets for sensitive data

### Performance
- Use multi-stage builds (already implemented)
- Enable Nginx gzip compression (configured)
- Implement proper caching headers
- Consider using a reverse proxy (Traefik, nginx-proxy)

### Monitoring
- Add logging aggregation (ELK stack, Fluentd)
- Implement health check endpoints
- Use monitoring tools (Prometheus, Grafana)
- Set up alerts for service failures

### Backup
- Regular database backups
- Backup volumes: `docker run --rm -v postgres_data:/data -v $(pwd):/backup alpine tar czf /backup/postgres_backup.tar.gz /data`

## CI/CD Integration

Example GitHub Actions workflow:

```yaml
name: Build and Deploy
on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build Docker images
        run: make build
      - name: Run tests
        run: make test
      - name: Deploy to staging
        run: make prod
```

## Support

For issues and questions:
1. Check logs: `make logs`
2. Verify service status: `make status`
3. Review environment configuration
4. Check Docker and Docker Compose versions