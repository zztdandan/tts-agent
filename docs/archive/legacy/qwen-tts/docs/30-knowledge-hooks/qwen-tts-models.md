---
title: Qwen-TTS 模型系列
description: Qwen3-TTS 模型架构与选型知识
tags: [knowledge, model, qwen-tts]
created: 2026-02-24
updated: 2026-02-24
status: skeleton
---

# Qwen-TTS 模型系列

> 🔗 **知识钩子** — 本文档为骨架，待后续补充详细内容。

## 模型概览

| 模型 | 参数量 | 特点 |
|------|--------|------|
| Qwen3-TTS-12Hz-1.7B-CustomVoice | 1.7B | 9 预设音色 + instruct 控制 |
| Qwen3-TTS-12Hz-1.7B-VoiceDesign | 1.7B | 自然语言描述生成音色 |
| Qwen3-TTS-12Hz-1.7B-Base | 1.7B | 3 秒音频克隆 |
| Qwen3-TTS-12Hz-0.6B-* | 0.6B | 轻量版 |

## 架构特点

### 核心组件

1. **Qwen3-TTS-Tokenizer-12Hz**
   - 语音编解码器
   - 16 codebook, 2048 vocab size
   - 12.5 FPS 压缩率

2. **Dual-Track Streaming**
   - 流式 + 非流式双模式
   - 首包延迟 ~97ms

### 模型类型对比

| 类型 | 用途 | 输入 |
|------|------|------|
| CustomVoice | 预设音色 | speaker + text + instruct |
| VoiceDesign | 音色设计 | text + instruct（描述音色） |
| Base | 声音克隆 | text + ref_audio + ref_text |

---

## 📝 待补充内容

> 以下内容由用户后续填充

### 声学模型架构

<!-- TODO: 补充模型架构图解 -->

### Codebook 设计

<!-- TODO: 补充 codebook 原理 -->

### 与其他 TTS 模型对比

<!-- TODO: CosyVoice, F5-TTS, etc. -->

### 性能基准

<!-- TODO: WER, SIM, latency 数据 -->

---

## 相关链接

- [Qwen3-TTS Paper](https://arxiv.org/abs/2601.15621)
- [HuggingFace Model Card](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice)
- [GitHub Repository](https://github.com/QwenLM/Qwen3-TTS)

## 相关文档

- [[../10-runbook/01-quick-start|快速开始]]
- [[text-splitting-algorithm|文本切割算法]]
