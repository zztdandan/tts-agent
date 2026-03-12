---
title: WSL2 CUDA 指南
description: WSL2 + NVIDIA GPU + CUDA + PyTorch 环境配置
tags: [troubleshooting, wsl2, cuda, nvidia]
created: 2026-02-24
updated: 2026-02-24
---

# WSL2 CUDA 指南

## 核心概念

### PyTorch Wheel 不包含 nvcc

PyTorch pip wheel 是**运行时**包：
- ✅ 包含：编译好的 CUDA kernels、cuBLAS/cuDNN 绑定
- ❌ 不包含：nvcc 编译器、CUDA 头文件

**结论**：运行 PyTorch 不需要 CUDA Toolkit，但**编译 CUDA 扩展**（如 flash-attn）需要。

### WSL2 驱动机制

```
Windows (NVIDIA Driver) ←────stub────→ WSL2 (libcuda.so)
```

**关键规则**：
1. NVIDIA 驱动**只装在 Windows 侧**
2. WSL2 自动获得驱动 stub
3. **不要在 WSL2 中安装 Linux 驱动**（会破坏 GPU 访问）

## 版本兼容

| 组件 | 要求 |
|------|------|
| Windows 驱动 | R495+ |
| WSL 内核 | 5.10.16.3+ |
| GPU | Pascal 或更新 |
| Windows | 11 或 10 19044+ |

## 快速检查

```bash
# 检查 GPU
nvidia-smi

# 检查 PyTorch CUDA
python -c "import torch; print(f'CUDA: {torch.cuda.is_available()}, Device: {torch.cuda.get_device_name(0)}')"
```

## 安装 CUDA Toolkit（可选）

**仅在需要编译 CUDA 扩展时安装**

1. 访问 [NVIDIA CUDA Downloads](https://developer.nvidia.com/cuda-downloads)
2. 选择：Linux → x86_64 → **WSL-Ubuntu** → 2.0 → deb (local)
3. 安装（**不要安装驱动**）：

```bash
sudo apt-get install cuda-toolkit-12-8
```

> **重要**：使用 `cuda-toolkit-12-8` 而非 `cuda-12-8`，后者会包含驱动包。

4. 设置环境变量：

```bash
export CUDA_HOME=/usr/local/cuda-12.8
export PATH=$CUDA_HOME/bin:$PATH
export LD_LIBRARY_PATH=$CUDA_HOME/lib64:$LD_LIBRARY_PATH
```

## 常见问题

### nvcc not found

**原因**：未安装 CUDA Toolkit 或未设置 PATH

**解决**：
```bash
export PATH=/usr/local/cuda-12.8/bin:$PATH
```

### CUDA_HOME not set

**原因**：环境变量未配置

**解决**：
```bash
export CUDA_HOME=/usr/local/cuda-12.8
```

### 驱动被覆盖

**症状**：`nvidia-smi` 报错

**原因**：错误安装了 Linux NVIDIA 驱动

**解决**：卸载 Linux 驱动，重启 WSL
```bash
sudo apt-get purge nvidia-*
wsl --shutdown  # 在 Windows PowerShell 中执行
```

## 场景对照表

| 场景 | 需要 CUDA Toolkit | 需要 nvcc |
|------|------------------|-----------|
| 运行 PyTorch CUDA | ❌ | ❌ |
| 从源码编译 PyTorch | ✅ | ✅ |
| 安装 flash-attn（有预编译 wheel） | ❌ | ❌ |
| 安装 flash-attn（从源码编译） | ✅ | ✅ |
| 编译自定义 CUDA kernel | ✅ | ✅ |

## 相关链接

- [NVIDIA CUDA on WSL User Guide](https://docs.nvidia.com/cuda/wsl-user-guide/index.html)
- [PyTorch CUDA 安装](https://pytorch.org/get-started/locally/)
- [[flash-attn-installation|flash-attn 安装]]
