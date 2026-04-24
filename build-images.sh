#!/bin/bash
# DBPs Platform - Build Docker Images
# Generates portable images for macOS and Windows

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$SCRIPT_DIR"

echo "=========================================="
echo "DBPs Platform - Docker Image Builder"
echo "=========================================="
echo ""

# Default values
IMAGE_TAG="dbps-platform"
BACKEND_TAG="dbps-backend:latest"
FRONTEND_TAG="dbps-frontend:latest"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --tag|--image-tag)
      IMAGE_TAG="$2"
      shift 2
      ;;
    --no-cache)
      NO_CACHE="--no-cache"
      shift
      ;;
    --push)
      PUSH=true
      shift
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

echo "Building Backend (CPU)..."
echo "------------------------"
docker build \
  $NO_CACHE \
  -t dbps-backend:cpu \
  -f "$PROJECT_ROOT/data-analysis-on-DBPs/Dockerfile.cpu" \
  "$PROJECT_ROOT/data-analysis-on-DBPs"

echo ""
echo "Building Frontend..."
echo "-------------------"
docker build \
  $NO_CACHE \
  -t dbps-frontend:latest \
  -f "$PROJECT_ROOT/timeseries-frontend/Dockerfile" \
  "$PROJECT_ROOT/timeseries-frontend"

echo ""
echo "=========================================="
echo "Build Complete!"
echo "=========================================="
echo ""
echo "Images created:"
echo "  - dbps-backend:cpu"
echo "  - dbps-frontend:latest"
echo ""
echo "To run:"
echo "  docker run -d -p 5555:5555 --name dbps-backend dbps-backend:cpu"
echo "  docker run -d -p 8080:80 --name dbps-frontend dbps-frontend:latest"
echo ""
echo "Or use docker-compose:"
echo "  docker-compose up"
