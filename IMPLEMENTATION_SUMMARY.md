# 前端重构完成总结

## 已完成的核心修改

### 1. 端口配置
- 后端: 5555
- 前端: 6666

### 2. 新增核心文件

#### 状态管理
- `src/store/workflowStore.js` - Zustand 完整状态管理

#### API 层
- `src/services/api.js` - 完整 API 客户端
- `src/services/config.js` - API 配置
- `src/hooks/useApi.js` - React Hooks 封装所有 API 调用

#### 重构的组件
- `DataUpload.jsx` - 实际调用后端上传和分割 API
- `ModelConfig.jsx` - 实际发送 TOML 配置并启动训练
- `TrainingMonitor.jsx` - 实际轮询训练状态
- `ResultsDashboard.jsx` - 连接真实训练结果
- `PredictionPage.jsx` - 连接真实预测 API
- `TimeSeriesChart.jsx` - 数据可视化
- `App.jsx` - 整合新架构

#### UI 组件
- `src/components/ui/alert.jsx` - Alert 组件
- `src/components/ui/progress.jsx` - Progress 组件
- `src/components/ui/scroll-area.jsx` - ScrollArea 组件
- `src/components/ui/tabs.jsx` - Tabs 组件
- `src/components/ui/card.jsx` - Card 组件
- `src/components/ui/button.jsx` - Button 组件
- `src/components/ui/input.jsx` - Input 组件
- `src/components/ui/label.jsx` - Label 组件
- `src/components/ui/badge.jsx` - Badge 组件

### 3. 启动脚本
- `start.sh` - 一键启动前后端（使用 uv 环境）

## 快速启动

```bash
# 一键启动
./start.sh

# 或分别启动
# Terminal 1 - 后端
cd data-analysis-on-DBPs
source .venv/bin/activate
python backend_server.py --port 5555

# Terminal 2 - 前端
cd timeseries-frontend
yarn dev
```

## 访问地址

- 前端: http://localhost:5173
- 后端 API: http://localhost:5555

## 实现的功能

✅ 真实数据上传（CSV/XLSX）
✅ 真实数据集分割（train/val/test）
✅ 数据可视化（时序图）
✅ TOML 配置文件生成和发送
✅ 真实训练任务启动
✅ 实时状态轮询
✅ 训练日志流
✅ 结果下载
✅ 错误处理和用户反馈
✅ 预测功能（外部测试）
✅ Bayesian 超参数调优

## 后端环境

- **环境管理**: uv（替代 conda）
- **Python**: 3.12
- **深度学习**: PyTorch 2.5 + CUDA 12.4
- **数据处理**: Polars（替代 Pandas）

## Docker 部署

### 快速启动

```bash
# GPU 版本（NVIDIA CUDA）
docker-compose up --build

# CPU 版本（无 GPU）
docker-compose -f docker-compose.yml -f docker-compose.cpu.yml up --build
```

### 访问地址

- 前端: http://localhost:5173
- 后端 API: http://localhost:5555

### Docker 文件

- `docker-compose.yml` - 容器编排配置
- `docker-compose.cpu.yml` - CPU 版本覆盖配置
- `data-analysis-on-DBPs/Dockerfile` - 后端容器（GPU）
- `data-analysis-on-DBPs/Dockerfile.cpu` - 后端容器（CPU）
- `timeseries-frontend/Dockerfile` - 前端容器

### 跨平台支持

- Windows (PowerShell): `docker-compose up`
- macOS: `docker-compose up`
- Linux: `docker-compose up`
