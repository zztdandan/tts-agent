---
title: 模型下载
description: Qwen3-TTS 模型权重下载方法
tags: [runbook, model, download]
created: 2026-02-24
updated: 2026-02-24
---

# 模型下载

## 模型说明

| 模型 | 大小 | 用途 |
|------|------|------|
| Qwen3-TTS-Tokenizer-12Hz | ~650MB | 语音编解码器 |
| Qwen3-TTS-12Hz-1.7B-CustomVoice | ~3.5GB | 主模型（9 预设音色 + instruct 控制） |

## 方法一：ModelScope Python API（推荐）

```bash
uv run python -c "
from modelscope.hub.snapshot_download import snapshot_download

snapshot_download('Qwen/Qwen3-TTS-Tokenizer-12Hz', local_dir='./models/Qwen3-TTS-Tokenizer-12Hz')
snapshot_download('Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice', local_dir='./models/Qwen3-TTS-12Hz-1.7B-CustomVoice')
"
```

**优点**：绕过 CLI 工具依赖问题，直接调用 Python API

## 方法二：HuggingFace CLI

```bash
# 安装 CLI
uv pip install "huggingface_hub[cli]"

# 国内加速
export HF_ENDPOINT=https://hf-mirror.com

# 下载
huggingface-cli download Qwen/Qwen3-TTS-Tokenizer-12Hz --local-dir ./models/Qwen3-TTS-Tokenizer-12Hz
huggingface-cli download Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice --local-dir ./models/Qwen3-TTS-12Hz-1.7B-CustomVoice
```

## 方法三：ModelScope CLI（需要 setuptools）

```bash
# 确保 setuptools 已安装
uv add setuptools

# 下载
uv run modelscope download --model Qwen/Qwen3-TTS-Tokenizer-12Hz --local_dir ./models/Qwen3-TTS-Tokenizer-12Hz
uv run modelscope download --model Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice --local_dir ./models/Qwen3-TTS-12Hz-1.7B-CustomVoice
```

> 如果遇到 `ModuleNotFoundError: No module named 'pkg_resources'`，请使用方法一。

## 验证下载

```bash
ls -la ./models/

# 应该看到：
# Qwen3-TTS-12Hz-1.7B-CustomVoice/
# Qwen3-TTS-Tokenizer-12Hz/
```

## 相关

- [[01-quick-start|快速开始]]
- [[../20-troubleshooting/pitfalls-summary|踩坑总结]] — modelscope CLI 问题
