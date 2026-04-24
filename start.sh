#!/bin/bash

# DBPs Deep Learning Platform - Startup Script
# This script starts both the backend and frontend servers

echo "============================================================"
echo "DBPs Deep Learning Platform - Server Startup"
echo "============================================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if uv is available
if ! command -v uv &> /dev/null; then
    UV_PATH="$HOME/.local/bin/uv"
    if [ -f "$UV_PATH" ]; then
        export PATH="$HOME/.local/bin:$PATH"
        echo -e "${GREEN}Found uv at $UV_PATH${NC}"
    else
        echo -e "${YELLOW}uv not found. Install with: curl -LsSf https://astral.sh/uv/install.sh | sh${NC}"
        echo -e "${RED}Error: uv is required but not installed${NC}"
        exit 1
    fi
fi

# Check if Node.js is available
if ! command -v node &> /dev/null; then
    echo -e "${RED}Error: Node.js is not installed${NC}"
    exit 1
fi

# Get the script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Backend directory
BACKEND_DIR="$SCRIPT_DIR/data-analysis-on-DBPs"
FRONTEND_DIR="$SCRIPT_DIR/timeseries-frontend"

echo -e "${YELLOW}Starting Backend Server (Port 5555)...${NC}"
echo "------------------------------------------------------------"

# Check if port 5555 is already in use
if lsof -Pi :5555 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo -e "${YELLOW}Warning: Port 5555 is already in use. Trying to connect to existing server...${NC}"
else
    cd "$BACKEND_DIR"

    # Check if uv venv exists, create if not
    if [ ! -d ".venv" ]; then
        echo -e "${YELLOW}Creating uv virtual environment with Python 3.12...${NC}"
        uv python install 3.12 || { echo -e "${RED}Failed to install Python 3.12${NC}"; exit 1; }
        uv venv .venv --python python3.12
    fi

    # Install dependencies (torch needs custom index for CUDA)
    echo -e "${YELLOW}Installing PyTorch with CUDA...${NC}"
    uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

    echo -e "${YELLOW}Syncing dependencies...${NC}"
    uv pip install flask flask-cors polars scikit-learn xgboost lightgbm catboost optuna tomli tomli-w matplotlib python-dateutil openpyxl onnx

    # Activate venv and start backend
    source .venv/bin/activate
    echo -e "${GREEN}Virtual environment activated: $(python --version)${NC}"

    python backend_server.py --port 5555 &
    BACKEND_PID=$!
    cd "$SCRIPT_DIR"

    echo -e "${GREEN}Backend server started with PID: $BACKEND_PID${NC}"

    # Wait for backend to be ready
    echo "Waiting for backend to be ready..."
    for i in {1..30}; do
        if curl -s http://localhost:5555/health >/dev/null 2>&1; then
            echo -e "${GREEN}Backend is ready!${NC}"
            break
        fi
        sleep 1
        echo -n "."
    done
fi

echo ""
echo -e "${YELLOW}Starting Frontend Server (Port 5173)...${NC}"
echo "------------------------------------------------------------"

# Check if node_modules exists
if [ ! -d "$FRONTEND_DIR/node_modules" ]; then
    echo -e "${YELLOW}Installing frontend dependencies...${NC}"
    cd "$FRONTEND_DIR"
    yarn install
    cd "$SCRIPT_DIR"
fi

# Start frontend in background
cd "$FRONTEND_DIR"
yarn dev &
FRONTEND_PID=$!
cd "$SCRIPT_DIR"

echo -e "${GREEN}Frontend server started with PID: $FRONTEND_PID${NC}"

echo ""
echo "============================================================"
echo -e "${GREEN}All servers started successfully!${NC}"
echo "============================================================"
echo ""
echo "Backend API: http://localhost:5555"
echo "Frontend App: http://localhost:5173"
echo ""
echo "Press Ctrl+C to stop all servers"
echo ""

# Wait for interrupt
trap "echo ''; echo 'Stopping servers...'; kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit 0" INT
wait
