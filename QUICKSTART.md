# Quick Start Guide

## DBPs Deep Learning Platform

This platform provides an end-to-end solution for time series analysis using deep learning and machine learning models.

### Prerequisites

- Python 3.10+
- Node.js 18+
- Conda (recommended)

### Installation

1. **Setup Backend Environment:**
```bash
cd data-analysis-on-DBPs
conda create -n dbps python=3.10
conda activate dbps

# Install PyTorch (with CUDA if available)
conda install pytorch pytorch-cuda=12.1 -c pytorch -c nvidia

# Install other dependencies
pip install flask flask-cors xgboost lightgbm catboost polars optuna tomli tomli-w scikit-learn matplotlib
```

2. **Setup Frontend:**
```bash
cd timeseries-frontend
yarn install
```

### Running the Application

#### Option 1: Using the Startup Script (Recommended)

```bash
# From the project root
python start_servers.py
```

This will start both backend (port 8310) and frontend (port 110) automatically.

#### Option 2: Manual Startup

**Terminal 1 - Backend:**
```bash
cd data-analysis-on-DBPs
conda activate dbps
python backend_server.py --port 8310
```

**Terminal 2 - Frontend:**
```bash
cd timeseries-frontend
yarn dev
```

### Accessing the Application

- **Frontend App:** http://localhost:5173
- **Backend API:** http://localhost:5555
- **API Health Check:** http://localhost:5555/health

### Usage Workflow

1. **Data Upload**
   - Go to the "Data" tab
   - Upload CSV or Excel files
   - Preview data and column types

2. **Data Splitting**
   - Configure train/validation/test ratios
   - Choose sequential (time-preserving) or tabular (random) splitting

3. **Model Configuration**
   - Select model type (Deep Learning or ML)
   - Configure hyperparameters
   - Choose between manual training or Bayesian autotune

4. **Training**
   - Monitor training progress
   - View real-time logs
   - Track loss curves

5. **Results & Prediction**
   - View training metrics
   - Download trained models
   - Run predictions on new data

### Important Notes

#### GBDT Models (XGBoost, LightGBM, CatBoost)

⚠️ **Single Output Only**: These models can only predict **one target variable at a time**. Unlike neural networks (MLP, LSTM, etc.), they cannot perform multi-output regression. When using these models, please select only **one output column**.

#### GPU Acceleration

For faster training, ensure you have:
- CUDA-capable GPU
- PyTorch with CUDA support installed
- Sufficient GPU memory for your model size

### Troubleshooting

**Backend won't start:**
- Check port 8310 is not in use: `lsof -i :8310`
- Ensure conda environment is activated
- Verify all dependencies are installed

**Frontend won't start:**
- Check port 110 is not in use: `lsof -i :110`
- Ensure `yarn install` was run successfully
- Check Node.js version (18+)

**Training fails:**
- Check GPU memory if using CUDA
- Verify input data format
- Check model configuration parameters

### API Documentation

See `timeseries-frontend/API_SPEC.md` for detailed API documentation.

### Project Documentation

- `CLAUDE.md` - This file - Project overview and architecture
- `QUICKSTART.md` - Quick start guide
- `API_SPEC.md` - Detailed API specification
- `BACKEND_GUIDE.md` - Backend development guide

## Development Team

[Your team/organization information here]

## License

[Specify your license here]
