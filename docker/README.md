# DBPs Time Series Analysis Platform - Docker Deployment

## Overview

This directory contains Docker configuration for deploying the DBPs platform on macOS and Windows.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running

## Quick Start

```bash
# Navigate to project root
cd /path/to/dbps

# Build and start all services
docker-compose up --build

# Access the application
# Frontend: http://localhost:8080
# Backend API: http://localhost:5555
```

## Services

| Service | Image | Ports | Description |
|---------|-------|-------|-------------|
| Backend | `dbps-backend:cpu` | 5555 | Flask API server |
| Frontend | `dbps-frontend:latest` | 8080 | Nginx web server with API proxy |

## Docker Commands

```bash
# Build images
docker-compose build

# Start services (foreground)
docker-compose up

# Start services (background)
docker-compose up -d

# View logs
docker-compose logs -f

# View logs for specific service
docker-compose logs -f backend
docker-compose logs -f frontend

# Stop services
docker-compose down

# Rebuild and start
docker-compose up --build

# Remove volumes (clean slate)
docker-compose down -v
```

## Building Portable Images

Use the build script to create portable images:

```bash
# Build all images
./build-images.sh

# Build with custom tag
./build-images.sh --tag my-registry.com/dbps:v1.0

# Build and push to registry
./build-images.sh --tag my-registry.com/dbps:v1.0 --push
```

## GPU Support

For GPU acceleration (NVIDIA GPUs):

1. Install [nvidia-container-toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html)
2. Edit `docker-compose.yml` and change backend dockerfile to `Dockerfile.gpu`
3. Run with:
   ```bash
   docker-compose up --build
   ```

## Persistent Data

Docker volumes are used for:
- `/app/outputs` - Trained models and results
- `/app/uploads` - Uploaded datasets
- `/app/data` - Sample datasets (read-only)

Data persists between container restarts.

## Network

Services communicate via internal Docker network:
- Frontend proxies API requests to Backend via nginx
- Backend available at `http://backend:5555` (internal)
- Frontend available at `http://frontend:80` (internal)

External access:
- Frontend: http://localhost:8080
- Backend API: http://localhost:5555

## Troubleshooting

### Port already in use
```bash
# Check what's using the port
lsof -i :8080
lsof -i :5555

# Kill the process or change port in docker-compose.yml
```

### Backend health check fails
```bash
# Check backend logs
docker-compose logs backend

# Verify backend started correctly
docker exec dbps-backend python backend_server.py --help
```

### Frontend shows "Connection Refused"
- Wait for backend to be healthy (automatic with docker-compose)
- Check nginx proxy configuration in `nginx.conf`

### Build fails
```bash
# Clean Docker cache
docker builder prune

# Rebuild with no cache
docker-compose build --no-cache
```
