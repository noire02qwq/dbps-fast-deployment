# DBPs Deep Learning Platform - Project Documentation

## Project Overview

This is a full-stack deep learning platform for time series analysis of Dissolved By-Products (DBPs) in water treatment systems. It consists of a Flask backend for model training/prediction and an Electron+React frontend for user interaction.

## Project Structure

```
/home/amoris/dbps/
├── data-analysis-on-DBPs/          # Backend - Deep Learning Research
│   ├── backend_server.py           # Flask API server (port 5555)
│   ├── pyproject.toml             # uv project configuration
│   ├── models/                    # PyTorch model implementations
│   │   ├── lstm_regressor.py
│   │   ├── mlp_regressor.py
│   │   ├── transformer_regressor.py
│   │   ├── xgboost_regressor.py
│   │   └── ...
│   ├── scripts/
│   │   ├── train.py               # Main training script
│   │   ├── autotune.py           # Bayesian optimization
│   │   ├── test.py               # Model testing
│   │   └── split_data.py         # Dataset splitting
│   ├── data/                      # Datasets
│   └── outputs/                   # Training outputs
│
└── timeseries-frontend/           # Frontend - Electron + React
    ├── src/
    │   ├── main/index.js          # Electron main process
    │   ├── renderer/
    │   │   ├── App.jsx           # Main app component
    │   │   ├── components/
    │   │   │   ├── DataUpload.jsx
    │   │   │   ├── ModelConfig.jsx    # Model selection & config
    │   │   │   ├── TrainingMonitor.jsx
    │   │   │   └── ...
    │   │   └── services/
    │   │       ├── api.js        # API client
    │   │       └── config.js     # Backend config
    │   └── preload/index.js
    ├── package.json
    └── API_SPEC.md                # API specification
```

## Architecture

### Backend (Port 5555)

The Flask backend provides REST API endpoints for:

1. **Data Management**
   - `POST /api/v1/data/upload` - Upload CSV/Excel files
   - `GET /api/v1/data/info/<id>` - Get dataset information
   - `POST /api/v1/data/split` - Split dataset into train/val/test

2. **Training**
   - `POST /api/v1/train` - Start training job
   - `GET /api/v1/train/<id>/status` - Get training status
   - `POST /api/v1/train/<id>/stop` - Stop training

3. **Hyperparameter Tuning (Bayesian Optimization)**
   - `POST /api/v1/tune` - Start tuning job
   - `GET /api/v1/tune/<id>/status` - Get tuning status

4. **Testing & Prediction**
   - `POST /api/v1/test` - Test model on test set
   - `POST /api/v1/predict` - Run prediction on new data

5. **Model Management**
   - `GET /api/v1/models` - List all models
   - `GET /api/v1/models/<id>` - Get model details
   - `DELETE /api/v1/models/<id>` - Delete model
   - `GET /api/v1/models/<id>/download` - Download model

### Frontend (Port 6666)

The Electron frontend provides a user interface with:

1. **Data Tab** - Upload and preview datasets
2. **Visualize Tab** - Plot time series data
3. **Model Tab** - Configure model architecture and hyperparameters
4. **Training Tab** - Monitor training progress with real-time logs
5. **Results Tab** - View training results and metrics
6. **Prediction Tab** - Run inference on new data

## Key Features

### Supported Models

**Deep Learning (Neural Networks)** - Support multi-output:
- MLP (Multi-Layer Perceptron)
- LSTM (Long Short-Term Memory)
- RNN (Recurrent Neural Network)
- GRU (Gated Recurrent Unit)
- Transformer

**Machine Learning (GBDT)** - Single output only:
- XGBoost (single output only)
- LightGBM (single output only)
- CatBoost (single output only)

> **Note**: GBDT models (XGBoost, LightGBM, CatBoost) can only predict **one target variable at a time**. They cannot perform multi-output regression like neural networks. When using these models, select only one output column.

### Training Features

- **Manual Training**: Fixed hyperparameters
- **Bayesian Autotune**: Automatic hyperparameter optimization using Optuna
- **Data Modes**:
  - Sequential: Preserves time order (for time series)
  - Tabular: Random shuffling (for non-sequential data)

### Data Processing

- CSV and Excel file support
- Automatic column type detection
- Data normalization/standardization
- Train/Validation/Test splitting
- Time series windowing for sequential models

## Running the Project

### Prerequisites

- Python 3.12+ with uv
- Node.js 18+ with Yarn
- CUDA (optional, for GPU acceleration)

### Backend Setup (uv)

```bash
cd data-analysis-on-DBPs

# Install uv if not available
curl -LsSf https://astral.sh/uv/install.sh | sh

# Create virtual environment
uv venv .venv --python 3.12
source .venv/bin/activate

# Install PyTorch with CUDA 12.4
uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

# Install all dependencies
uv pip install flask flask-cors polars scikit-learn xgboost lightgbm catboost optuna tomli tomli-w matplotlib python-dateutil openpyxl

# Start the backend server
python backend_server.py --port 5555
```

### Frontend Setup

```bash
cd timeseries-frontend

# Install dependencies
npm install

# Run in development mode (Electron + Vite HMR)
npx electron-vite dev
```

Frontend (dev): http://localhost:5173 (loaded by Electron)
Backend API: http://localhost:5555

### Docker Deployment (macOS/Windows)

#### Prerequisites
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running

#### Quick Start

```bash
cd /home/amoris/dbps

# Build and start all services
docker-compose up --build

# Access the application
# Frontend: http://localhost:8080
# Backend API: http://localhost:5555
```

#### Docker Commands

```bash
# Build images only (no start)
docker-compose build

# Start in detached mode
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Rebuild and start
docker-compose up --build
```

#### Docker Images

| Service | Image | Ports | Description |
|---------|-------|-------|-------------|
| Backend | `dbps-backend:cpu` | 5555 | Flask API server (CPU) |
| Frontend | `dbps-frontend:latest` | 8080 | Nginx web server |

#### GPU Support (Optional)

For GPU acceleration, use the CUDA Dockerfile:

```bash
# Edit docker-compose.yml and change:
# dockerfile: Dockerfile.gpu

# Then run with nvidia-docker
docker-compose up --build
```

#### Building Portable Images

```bash
# Build all images
./build-images.sh

# Build with custom tag
./build-images.sh --tag my-registry.com/dbps:v1.0

# Build and push to registry
./build-images.sh --tag my-registry.com/dbps:v1.0 --push
```

### API Testing

```bash
# Health check
curl http://localhost:5555/health

# Upload data
curl -X POST -F "file=@data.csv" http://localhost:5555/api/v1/data/upload

# Start training
curl -X POST http://localhost:5555/api/v1/train \
  -H "Content-Type: application/json" \
  -d '{
    "datasetId": "...",
    "modelType": "LSTM",
    "modelConfig": {...},
    "trainingConfig": {...},
    "dataConfig": {...}
  }'
```

## Development Notes

### Backend Architecture

- **Flask**: Web framework
- **uv**: Fast Python package manager
- **Threading**: Background job execution
- **Subprocess**: Calls to existing training scripts
- **In-memory storage**: Job status and results
- **Data**: Uses Polars for all data processing (not pandas)

### Frontend Architecture

- **Electron**: Desktop app framework (electron-vite)
- **React 19**: UI library
- **Vite**: Build tool (electron-vite)
- **Tailwind CSS**: Styling
- **Recharts**: Charts and visualizations
- **Radix UI**: UI primitives
- **Zustand**: State management (persisted to localStorage)

### Workflow State Management

The frontend uses Zustand for global state management:
- `workflowStore.js` - Manages workflow steps, dataset, split config, model config, training state
- Data/config state is persisted to localStorage for page refresh recovery
- **Training and tuning state is NOT persisted** (jobId, status, logs, result — resets on refresh)
- Auto-navigation: clicking Start Training/Autotune on Model page automatically navigates to Training tab
- Workflow: Data Upload -> Column Config -> Data Split -> Model Config -> Training -> Results/Test -> Prediction

### Training Monitor Features
- Real-time log streaming via status polling (2s interval)
- Loss curve rendering: train/val loss over epochs via `/api/v1/jobs/<jobId>/loss-history`
- Polls every 5s during training, fetches once after completion
- GBDT models: loss history merged from per-target `loss_history_<target>.csv` files

### Results Dashboard Features
- Test evaluation with metrics (MSE, RMSE, MAE, R²)
- Per-output-variable true vs predicted line chart
- Per-output-variable y=x scatter plot with Recharts ReferenceLine
- Output variable selector for multi-output models
- Data fetched from `/api/v1/jobs/<jobId>/test-comparison`

### API Response Format

All backend API responses follow: `{"success": true/false, "data": {...}, "error": {...}}`
- Frontend accesses `response.data.xxx` after `handleResponse` returns the parsed JSON
- Upload response includes: `datasetId`, `columns: [{name, type}]`, `rowCount`
- Train result includes: `modelDir` (parsed from training output logs), `configPath`
- Test/Predict result includes: `metrics: {mse, rmse, mae, r2}`, `output`

### Key Files

**Backend:**
- `backend_server.py` - Main Flask application (port 5555)
- `scripts/train.py` - Training script
- `scripts/autotune.py` - Bayesian optimization (Optuna)
- `scripts/test.py` - Model testing
- `scripts/split_data.py` - Data splitting

**Frontend (`timeseries-frontend/src/renderer/src/`):**
- `App.jsx` - Main React component with auto-navigation
- `components/DataUpload.jsx` - Data upload and column configuration
- `components/ModelConfig.jsx` - Model configuration and training start
- `components/TrainingMonitor.jsx` - Training monitoring with loss curve
- `components/ResultsDashboard.jsx` - Results with charts
- `components/PredictionPage.jsx` - External prediction
- `components/TimeSeriesChart.jsx` - Data visualization
- `store/workflowStore.js` - Zustand state management
- `services/api.js` - API client with outputApi.getLossHistory / getTestComparison
- `services/config.js` - API endpoint configuration

## License

[Specify your license here]

## Contact

For issues or questions, please open an issue on the repository.
