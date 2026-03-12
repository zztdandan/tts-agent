---
title: Qwen3-TTS 项目文档
description: 本地语音合成服务完整文档入口
tags: [moc, index]
aliases: ["文档入口", "Docs Index"]
created: 2026-02-24
updated: 2026-02-24
---

# Qwen3-TTS 项目文档

> 基于 Qwen3-TTS-1.7B-CustomVoice 的本地语音合成服务

## 快速导航

### 运行手册
- [[10-runbook/01-quick-start|快速开始]] — 5 分钟上手指南
- [[10-runbook/02-model-download|模型下载]] — ModelScope/HF 下载方法
- [[10-runbook/03-run-service|运行服务]] — 启动 Web 服务

### 故障排查
- [[20-troubleshooting/pitfalls-summary|踩坑总结]] — 5 大问题及解决方案
- [[20-troubleshooting/flash-attn-installation|flash-attn 安装]] — 预编译轮子安装
- [[20-troubleshooting/wsl2-cuda-guide|WSL2 CUDA 指南]] — 环境配置详解

### 知识钩子
- [[30-knowledge-hooks/qwen-tts-models|Qwen-TTS 模型系列]] — 模型选型知识（待补充）
- [[30-knowledge-hooks/text-splitting-algorithm|文本切割算法]] — 长文本处理（待补充）

## 项目结构

```
qwen-tts-test/
├── app.py              # Flask 后端
├── static/index.html   # 前端页面
├── models/             # 模型权重
├── tests/              # 测试脚本
├── pyproject.toml      # uv 项目配置
└── docs/               # 本文档目录
```

## 核心配置

| 项目 | 值 |
|------|-----|
| Python | 3.12+ |
| GPU 显存 | 16GB (RTX 4080/4090) |
| CUDA | 12.x |
| 模型 | Qwen3-TTS-12Hz-1.7B-CustomVoice |
| 音色数 | 9 |
| 语言数 | 11 |

## 相关链接

- [Qwen3-TTS HuggingFace](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice)
- [Qwen3-TTS GitHub](https://github.com/QwenLM/Qwen3-TTS)
- [uv 官方文档](https://docs.astral.sh/uv/)
