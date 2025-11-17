# Figure 15 复现指南 / Figure 15 Reproduction Guide

## 概述 / Overview

Figure 15 评估了不同 KV cache 管理方案在不同批次大小下的性能表现。

Figure 15 evaluates the performance of different KV cache management schemes across varying batch sizes.

## 系统要求 / System Requirements

### 硬件 / Hardware
- **GPU**: NVIDIA RTX A6000 (48GB) 或同等级别的 GPU
- **内存**: 至少 96GB DDR4
- **存储**: 至少 50GB 可用空间（用于模型下载）

### 软件 / Software
- **操作系统**: Linux (Ubuntu 20.04+ 推荐)
- **CUDA**: 11.0+ (需要与 PyTorch 兼容的版本)
- **Python**: 3.9+
- **编译器**: g++ (支持 C++11)

## 预计运行时间 / Estimated Runtime

**220 分钟** (在 NVIDIA RTX A6000 GPU 上)

**220 minutes** (on NVIDIA RTX A6000 GPU)

## 快速开始 / Quick Start

### 1. 环境设置 / Environment Setup

```bash
# 克隆仓库 / Clone repository
cd InfiniGen_tzx

# 安装依赖 / Install dependencies
conda create -n infinigen python=3.9
conda activate infinigen
pip install -r requirements.txt

# 安装 speedup 实验所需包 / Install speedup packages
cd speedup
sh install.sh

# 设置 CUDA 路径 / Set CUDA path
export CUDA_HOME=/usr/local/cuda  # 根据实际路径调整 / Adjust to your CUDA path
```

### 2. 环境检查 / Check Environment

```bash
cd scripts/figure15
sh check_env.sh
```

这将检查：/ This will check:
- CUDA 安装 / CUDA installation
- GPU 可用性 / GPU availability
- Python 包 / Python packages
- 输入数据文件 / Input data files
- 磁盘空间 / Disk space

### 3. 运行实验 / Run Experiments

```bash
# 在 figure15 目录下 / In the figure15 directory
sh run.sh
```

**重要提示 / Important Notes:**
- 首次运行会下载 OPT-13B 模型 (~26GB)
- 需要稳定的网络连接和 HuggingFace 访问权限
- 确保有足够的磁盘空间

- First run will download OPT-13B model (~26GB)
- Requires stable internet connection and HuggingFace access
- Ensure sufficient disk space

## 实验组成 / Experiment Components

### 第一部分: UVM 实验 / Part 1: UVM Experiments

测试统一虚拟内存方法：/ Tests unified virtual memory approaches:
- **uvm**: UVM 基线实现 / UVM baseline
- **uvm_h2o**: 带 H2O 优化的 UVM / UVM with H2O optimization

### 第二部分: FlexGen 实验 / Part 2: FlexGen Experiments

测试 FlexGen 框架的不同优化：/ Tests FlexGen with different optimizations:
- **original**: FlexGen 基线 / FlexGen baseline
- **int4**: 4-bit KV cache 量化 / 4-bit quantization
- **h2o**: Heavy-Hitter Oracle 驱逐策略 / Heavy-Hitter Oracle eviction
- **infinigen**: InfiniGen 预取策略 / InfiniGen prefetching

## 详细文档 / Detailed Documentation

更多详细信息请查看：/ For more details, see:
```bash
cat speedup/scripts/figure15/README.md
```

## 当前环境状态 / Current Environment Status

⚠️ **注意**: 当前环境缺少以下组件 / **Note**: Current environment is missing:
- NVIDIA GPU
- CUDA toolkit

这些是运行实验的必需组件。请在具有以上配置的机器上运行实验。

These are required to run the experiments. Please run on a machine with the above configuration.

## 故障排除 / Troubleshooting

### 没有 GPU / No GPU
```
错误 / Error: nvidia-smi: command not found
解决 / Solution: 此实验需要 NVIDIA GPU，无法在纯 CPU 系统上运行
                This experiment requires an NVIDIA GPU, cannot run on CPU-only systems
```

### CUDA_HOME 未设置 / CUDA_HOME not set
```
错误 / Error: 编译 allocate.so 失败 / Compilation failures
解决 / Solution: export CUDA_HOME=/usr/local/cuda
```

### 内存不足 / Out of Memory
```
错误 / Error: CUDA out of memory
解决 / Solution: 减小批次大小或使用更大内存的 GPU / Reduce batch sizes or use GPU with more memory
```

### 模型下载问题 / Model Download Issues
```
错误 / Error: 无法下载 OPT-13B 模型 / Cannot download OPT-13B
解决 / Solution: 确保网络连接和 HuggingFace 访问权限 / Ensure internet connection and HuggingFace access
```

## 预期结果 / Expected Results

Figure 15 展示了不同 KV cache 管理方案的归一化吞吐量随批次大小的变化。InfiniGen 应该在较大批次大小时表现出更好的吞吐量扩展性。

Figure 15 shows the normalized throughput of different KV cache management schemes as batch size increases. InfiniGen should demonstrate better throughput scaling at larger batch sizes.

## 文件结构 / File Structure

```
speedup/scripts/figure15/
├── run.sh                 # 主运行脚本 / Main execution script
├── check_env.sh          # 环境检查脚本 / Environment check script
├── README.md             # 详细文档 / Detailed documentation
└── pg19_firstbook.txt    # 输入数据 / Input data
```

## 支持 / Support

如有问题，请参考：/ For issues, please refer to:
- 主 README: `InfiniGen_tzx/README.md`
- Speedup README: `speedup/README.md`
- Figure 15 README: `speedup/scripts/figure15/README.md`
