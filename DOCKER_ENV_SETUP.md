# Docker Environment Configuration Guide

## Environment Variables Setup

This project uses environment variables to configure the application for different environments (development, production, etc.).

### Available Environment Files

1. **`.env.development`** - For development mode
2. **`.env.production`** - For production mode
3. **`.env.example`** - Template with all available variables

### Setup Instructions

#### For Production Deployment:
```bash
# 1. Copy the production environment template
cp .env.production .env

# 2. Edit the .env file with your actual values
nano .env  # or use your preferred editor

# 3. Run with docker-compose
docker-compose up -d
```

#### For Development:
```bash
# 1. Copy the development environment template
cp .env.development .env

# 2. Edit the .env file with your development values
nano .env

# 3. Run development environment
docker-compose -f docker-compose.dev.yml up -d
```

### Environment Variables Description

| Variable | Description | Example |
|----------|-------------|---------|
| `VITE_API_BASE_URL` | Backend API URL | `https://api.example.com` |
| `VITE_GOOGLE_CLIENT_ID` | Google OAuth Client ID | `xxx.apps.googleusercontent.com` |
| `VITE_GOOGLE_REDIRECT_URI` | OAuth redirect URL | `https://yourdomain.com` |
| `VITE_APP_ENV` | Application environment | `production`, `development` |
| `GENERATE_SOURCEMAP` | Generate source maps | `true`, `false` |

### Docker Commands

#### Production:
```bash
# Build and run production
docker-compose up -d

# View logs
docker-compose logs -f frontend

# Stop services
docker-compose down
```

#### Development:
```bash
# Build and run development with hot reload
docker-compose -f docker-compose.dev.yml up -d

# View logs
docker-compose -f docker-compose.dev.yml logs -f frontend-dev

# Stop services
docker-compose -f docker-compose.dev.yml down
```

### Important Notes

1. **Build-time vs Runtime**: Frontend environment variables (VITE_*) are embedded during build time
2. **Security**: Never commit actual .env files with real credentials to version control
3. **Google OAuth**: Make sure redirect URIs match in Google Cloud Console
4. **API URL**: Ensure your backend API is accessible from the frontend container

### Troubleshooting

1. **Environment variables not loading**: Make sure .env file exists and variables start with `VITE_`
2. **Build fails**: Check if all required environment variables are set
3. **OAuth issues**: Verify Google Client ID and redirect URI configuration