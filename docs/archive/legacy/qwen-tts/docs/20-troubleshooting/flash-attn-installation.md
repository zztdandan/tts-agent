---
title: flash-attn 安装
description: 在 WSL2 环境下安装 flash-attn 的完整指南
tags: [troubleshooting, flash-attn, cuda]
created: 2026-02-24
updated: 2026-02-24
---

# flash-attn 安装

## 背景

flash-attn 是 Flash Attention 2 的 Python 包，可显著提升 Transformer 推理速度（30%~2x）并降低显存占用。

## 两种安装方式

### 方式一：预编译 Wheel（推荐）

**适用场景**：无 CUDA Toolkit，不想编译

```bash
# 从社区预编译仓库安装
uv pip install https://github.com/mjun0812/flash-attention-prebuild-wheels/releases/download/v0.7.16/flash_attn-2.8.3%2Bcu128torch2.10-cp312-cp312-linux_x86_64.whl
```

**版本匹配**：
- Platform: Linux x86_64
- Python: 3.12 (`cp312`)
- PyTorch: 2.10 (`torch2.10`)
- CUDA: 12.8 (`cu128`)

访问 [flashattn.dev](https://flashattn.dev/) 查找其他版本。

### 方式二：从源码编译

**适用场景**：有完整 CUDA Toolkit 环境

**前置条件**：
- CUDA Toolkit 12.x（包含 nvcc）
- `CUDA_HOME` 环境变量已设置
- 96GB+ RAM（或使用 `MAX_JOBS=4`）

```bash
# 设置环境变量
export CUDA_HOME=/usr/local/cuda-12.8
export PATH=$CUDA_HOME/bin:$PATH

# 编译安装
MAX_JOBS=4 uv pip install flash-attn --no-build-isolation
```

> **WSL2 注意**：必须安装 **WSL-Ubuntu** 版 CUDA Toolkit，不能用标准 Ubuntu 版，否则会覆盖 WSL 的驱动 stub。

## 常见错误

| 错误 | 原因 | 解决方案 |
|------|------|----------|
| `nvcc not found` | 无 CUDA Toolkit | 使用预编译 wheel |
| `CUDA_HOME not set` | 环境变量未设置 | `export CUDA_HOME=/usr/local/cuda-12.x` |
| `Out of memory` | 编译时内存不足 | `MAX_JOBS=4 pip install ...` |
| `tls handshake eof` | 网络问题 | 使用清华源 |

## 验证安装

```bash
uv run python -c "
import flash_attn
print('✅ flash-attn:', flash_attn.__version__)

import torch
print('✅ Flash SDP:', torch.backends.cuda.flash_sdp_enabled())
"
```

## 在代码中使用

```python
from qwen_tts import Qwen3TTSModel

model = Qwen3TTSModel.from_pretrained(
    "./models/Qwen3-TTS-12Hz-1.7B-CustomVoice",
    device_map="cuda:0",
    dtype=torch.bfloat16,
    attn_implementation="flash_attention_2",  # 启用 flash-attn
)
```

## 回退机制

如果 flash-attn 未安装，模型会自动使用 PyTorch 原生 attention：

```
Warning: flash-attn is not installed. Will only run the manual PyTorch version.
```

这只是性能稍差，不影响功能。

## 相关

- [[pitfalls-summary|踩坑总结]]
- [[wsl2-cuda-guide|WSL2 CUDA 指南]]
