---
title: 运行服务
description: Qwen3-TTS Web 服务启动与配置
tags: [runbook, service, flask]
created: 2026-02-24
updated: 2026-02-24
---

# 运行服务

## 启动命令

```bash
uv run python app.py
```

## 服务端点

| 端点 | 方法 | 说明 |
|------|------|------|
| `/` | GET | Web 界面 |
| `/api/speakers` | GET | 获取可用音色/语言列表 |
| `/api/synthesize` | POST | 语音合成 |
| `/api/health` | GET | 健康检查 |

## 合成 API

```bash
curl -X POST http://localhost:5000/api/synthesize \
  -H "Content-Type: application/json" \
  -d '{
    "text": "你好，欢迎使用语音合成服务。",
    "speaker": "vivian",
    "language": "chinese",
    "instruct": "用温柔亲切的语气朗读"
  }' \
  --output output.wav
```

### 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `text` | string | ✅ | 要合成的文本（支持几百字） |
| `speaker` | string | ❌ | 音色名，默认 `vivian` |
| `language` | string | ❌ | 语言，默认 `chinese` |
| `instruct` | string | ❌ | 语气/情感控制指令 |

### 可用音色

| 音色 | 描述 | 母语 |
|------|------|------|
| vivian | 明亮、略带棱角的年轻女声 | 中文 |
| serena | 温暖、温柔的年轻女声 | 中文 |
| uncle_fu | 低沉醇厚的中年男声 | 中文 |
| dylan | 清朗自然的京腔男声 | 北京话 |
| eric | 活泼略带沙哑的成都男声 | 四川话 |
| ryan | 节奏感强的动感男声 | 英语 |
| aiden | 阳光清晰的美式男声 | 英语 |
| ono_anna | 轻快俏皮的日语女声 | 日语 |
| sohee | 温暖富有情感的韩语女声 | 韩语 |

### 可用语言

`auto`, `chinese`, `english`, `japanese`, `korean`, `german`, `french`, `italian`, `portuguese`, `spanish`, `russian`

## 长文本处理

服务自动将长文本按语义切割：

1. 优先在句号/问号/感叹号处断开
2. 其次在逗号/分号处断开
3. 最后强制切割（每段 ≤ 250 字）
4. 段间自动添加 0.3s 静音

## 日志输出

```
==================================================
合成请求: 500 字符
音色: vivian | 语言: chinese
指令: 用温柔亲切的语气朗读...
文本分为 3 段
  [1/3] 人工智能是计算机科学的一个分支...
  [2/3] 该领域的研究包括机器人...
  [3/3] 人工智能从诞生以来...
合成完成: 156789 bytes
```

## 相关

- [[01-quick-start|快速开始]]
- [[../30-knowledge-hooks/text-splitting-algorithm|文本切割算法]]
