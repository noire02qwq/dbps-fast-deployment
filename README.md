# DBPs Fast Deployment

A Docker-based deployment configuration for the DBPs (Dissolved By-Products) Time Series Analysis Platform. This repository provides container orchestration and deployment scripts for easy cross-platform deployment.

## Repository Structure

This is a **deployment-only repository** containing Docker configuration. The core application code is maintained in separate repositories:

| Repository | Description |
|------------|-------------|
| [timeseries-frontend](https://github.com/noire02qwq/timeseries-frontend) | Electron + React Frontend |
| [data-analysis-on-DBPs](https://github.com/noire02qwq/data-analysis-on-DBPs) | Flask Backend API |

## Quick Start

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- Git

### Setup

```bash
# 1. Clone this deployment repository
git clone git@github.com:noire02qwq/dbps-fast-deployment.git
cd dbps-fast-deployment

# 2. Clone the frontend repository into this directory
git clone git@github.com:noire02qwq/timeseries-frontend.git

# 3. Clone the backend repository into this directory
git clone git@github.com:noire02qwq/data-analysis-on-DBPs.git

# 4. Build and start all services
docker-compose up --build

# 5. Access the platform
# Frontend: http://localhost:8080
# Backend API: http://localhost:5555
```

### After Initial Setup

```bash
# Start services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

## Project Structure

```
dbps-fast-deployment/
├── data-analysis-on-DBPs/     # Backend (cloned separately)
│   ├── Dockerfile.cpu        # CPU Docker image
│   ├── Dockerfile.gpu       # GPU Docker image
│   └── backend_server.py    # Flask API
│
├── timeseries-frontend/      # Frontend (cloned separately)
│   ├── Dockerfile            # Nginx Docker image
│   └── nginx.conf           # API proxy config
│
├── docker/                   # Docker documentation
├── docker-compose.yml        # Container orchestration
├── build-images.sh          # Image build script
└── README.md                # This file
```

## Features

- **Data Processing**: Upload CSV/Excel files, automatic column detection, train/val/test splitting
- **Visualization**: Interactive time series charting
- **Model Training**: 9 model types (MLP, LSTM, RNN, GRU, Transformer, XGBoost, LightGBM, CatBoost)
- **Hyperparameter Tuning**: Bayesian optimization via Optuna
- **Model Evaluation**: R², MSE, MAE, RMSE metrics
- **Prediction**: Run inference on external datasets

## Docker Commands

```bash
# Build images
docker-compose build

# Start (foreground)
docker-compose up

# Start (background)
docker-compose up -d

# Stop
docker-compose down

# Rebuild and start
docker-compose up --build

# View logs
docker-compose logs -f backend
docker-compose logs -f frontend
```

## GPU Support

For NVIDIA GPU acceleration:

1. Install [nvidia-container-toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html)
2. Edit `docker-compose.yml` and change backend dockerfile to `Dockerfile.gpu`
3. Run: `docker-compose up --build`

## Ports

| Service | Port | Description |
|---------|------|-------------|
| Frontend | 8080 | Web interface (nginx) |
| Backend API | 5555 | REST API (Flask) |

## Troubleshooting

### Port already in use
```bash
lsof -i :8080
lsof -i :5555
```

### Backend health check fails
```bash
docker-compose logs backend
```

### Clean rebuild
```bash
docker-compose down -v
docker builder prune
docker-compose up --build
```

## Updating Code

Since this repository only contains deployment configuration, updating the core projects:

```bash
# Update frontend
cd timeseries-frontend
git pull

# Update backend
cd data-analysis-on-DBPs
git pull

# Rebuild
docker-compose up --build
```

## License

See individual repositories for license information.

## Repositories

- **Deployment**: https://github.com/noire02qwq/dbps-fast-deployment
- **Frontend**: https://github.com/noire02qwq/timeseries-frontend
- **Backend**: https://github.com/noire02qwq/data-analysis-on-DBPs
