---
title: 踩坑总结
description: Qwen3-TTS 项目安装过程中的 5 大问题及解决方案
tags: [troubleshooting, pitfalls]
created: 2026-02-24
updated: 2026-02-24
---

# 踩坑总结

> 本文档汇总了从零开始搭建 Qwen3-TTS 本地服务过程中遇到的所有问题。

## 问题速查表

| # | 问题 | 根因 | 解决方案 |
|---|------|------|----------|
| 1 | nvidia-nvjitlink-cu12 下载失败 | PyPI 网络不稳定 | 清华源 + PyTorch CDN |
| 2 | sox 安装需要 sudo | 无 root 权限 | 12Hz 模型不需要 sox |
| 3 | flash-attn 编译失败 | 无 nvcc/CUDA_HOME | 使用预编译 wheel |
| 4 | modelscope 命令找不到 | CLI 不在 PATH | 使用 `uv run` 或 Python API |
| 5 | pkg_resources 缺失 | Python 3.12 缺 setuptools | `uv add setuptools` |

---

## 问题 1：nvidia-nvjitlink-cu12 下载失败

### 症状

```
× Failed to download nvidia-nvjitlink-cu12==12.8.93
╰▶ tls handshake eof
```

### 根因

PyPI (`files.pythonhosted.org`) 在中国网络环境下不稳定，尤其是 200MB+ 的大文件。

### 解决方案

**方案 A：清华源（推荐）**

```bash
# 全局配置
mkdir -p ~/.config/uv
cat > ~/.config/uv/uv.toml << 'EOF'
[[index]]
url = "https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple/"
default = true
EOF

uv cache clean && uv sync
```

**方案 B：项目级配置**

在 `pyproject.toml` 中：

```toml
[[tool.uv.index]]
url = "https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple/"
default = true

[[tool.uv.index]]
name = "pytorch"
url = "https://download.pytorch.org/whl/cu128"
explicit = true

[tool.uv.sources]
torch = { index = "pytorch" }
```

### 验证

```bash
uv run python -c "import torch; print(f'{torch.__version__}, CUDA: {torch.cuda.is_available()}')"
# 预期: 2.10.0+cu128, CUDA: True
```

---

## 问题 2：sox 安装需要 sudo

### 症状

```
E: Could not open lock file /var/lib/dpkg/lock-frontend - open (13: Permission denied)
```

### 根因

`sox` 是系统级包，需要 root 权限。但 **12Hz tokenizer 不依赖 sox**，只有 25Hz tokenizer 才需要。

### 解决方案

**无需处理**。本项目使用 12Hz 模型，不需要 sox。

### 验证

```bash
grep -r "sox" .venv/lib/python3.12/site-packages/qwen_tts/core/tokenizer_12hz/ --include="*.py"
# 无输出 = 不依赖 sox
```

### 消除警告

在 `app.py` 顶部添加：

```python
import warnings
warnings.filterwarnings("ignore", message=r"SoX could not be found")
```

---

## 问题 3：flash-attn 编译失败

### 症状

```
OSError: CUDA_HOME environment variable is not set.
nvcc was not found.
```

### 根因

PyTorch wheel 只包含 CUDA **运行时**，不包含 nvcc 编译器和 CUDA Toolkit。

### 解决方案

**使用预编译 wheel**（无需 CUDA Toolkit）：

```bash
# 从社区预编译仓库安装
uv pip install https://github.com/mjun0812/flash-attention-prebuild-wheels/releases/download/v0.7.16/flash_attn-2.8.3%2Bcu128torch2.10-cp312-cp312-linux_x86_64.whl
```

或访问 [flashattn.dev](https://flashattn.dev/) 选择匹配的版本。

### 验证

```bash
uv run python -c "import flash_attn; print(flash_attn.__version__)"
# 预期: 2.8.3
```

> **注意**：没有 flash-attn 也能运行，只是推理稍慢。模型加载时会自动回退到 PyTorch 原生 attention。

---

## 问题 4：modelscope 命令找不到

### 症状

```
modelscope: command not found
```

### 根因

CLI 工具安装在 `.venv/bin/modelscope`，不在系统 PATH 中。

### 解决方案

**方案 A：使用 `uv run`**

```bash
uv run modelscope download --model Qwen/xxx --local_dir ./models/xxx
```

**方案 B：使用 Python API（推荐）**

```bash
uv run python -c "
from modelscope.hub.snapshot_download import snapshot_download
snapshot_download('Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice', local_dir='./models/xxx')
"
```

---

## 问题 5：pkg_resources 缺失

### 症状

```
ModuleNotFoundError: No module named 'pkg_resources'
```

### 根因

Python 3.12+ 的 uv 环境默认不安装 setuptools（`pkg_resources` 是其子模块）。

### 解决方案

```bash
uv add setuptools
```

然后使用 **Python API** 而非 CLI（推荐）。

---

## 相关

- [[flash-attn-installation|flash-attn 安装详解]]
- [[wsl2-cuda-guide|WSL2 CUDA 指南]]
