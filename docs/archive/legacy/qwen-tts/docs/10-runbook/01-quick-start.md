---
title: 快速开始
description: 5 分钟启动 Qwen3-TTS 本地语音合成服务
tags: [runbook, quick-start]
created: 2026-02-24
updated: 2026-02-24
---

# 快速开始

## 环境要求

| 项目 | 要求 |
|------|------|
| Python | 3.12+ |
| GPU | NVIDIA 16GB 显存 (RTX 4080/4090) |
| CUDA | 12.x |
| 包管理器 | [uv](https://docs.astral.sh/uv/) |

## 安装步骤

### 1. 安装依赖

```bash
uv sync
```

> 注意：在中国网络环境下，项目已配置清华源 + PyTorch 官方 CDN，下载速度较快。

### 2. 下载模型

```bash
uv run python -c "
from modelscope.hub.snapshot_download import snapshot_download

print('下载 Tokenizer...')
snapshot_download('Qwen/Qwen3-TTS-Tokenizer-12Hz', local_dir='./models/Qwen3-TTS-Tokenizer-12Hz')

print('下载主模型 (约 3.5GB)...')
snapshot_download('Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice', local_dir='./models/Qwen3-TTS-12Hz-1.7B-CustomVoice')

print('完成!')
"
```

### 3. 启动服务

```bash
uv run python app.py
```

看到以下输出表示成功：

```
==================================================
正在加载 Qwen3-TTS 模型...
==================================================
✅ 模型加载完成
   可用音色: ['aiden', 'dylan', 'eric', 'ono_anna', 'ryan', 'serena', 'sohee', 'uncle_fu', 'vivian']
   支持语言: ['auto', 'chinese', 'english', ...]

🚀 服务地址: http://localhost:5000
```

### 4. 使用

浏览器打开 `http://localhost:5000`：

1. 粘贴文本（支持几百字，自动分段）
2. 选择音色（9 种预设）
3. 输入语气指令（可选）
4. 点击「合成语音」

## 验证安装

```bash
# 验证 PyTorch CUDA
uv run python -c "import torch; print(f'CUDA: {torch.cuda.is_available()}, Device: {torch.cuda.get_device_name(0)}')"

# 验证模型加载
uv run python tests/test_model_load.py

# 验证合成功能
uv run python tests/test_synthesize.py
```

## 下一步

- [[02-model-download|模型下载详解]] — 其他下载方式
- [[03-run-service|运行服务详解]] — 配置与参数
- [[../20-troubleshooting/pitfalls-summary|踩坑总结]] — 常见问题
