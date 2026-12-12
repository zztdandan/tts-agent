# 浏览器半双工口语练习系统实施计划

## 目标

构建一套面向浏览器的半双工口语练习系统，并将 `Whisper`、`CosyVoice`、`LiveKit`、Agent 型大模型拆分为彼此独立的服务。

本计划默认采用以下架构原则：

- `Whisper` 封装为独立 STT 服务。
- `CosyVoice` 封装为独立 TTS 服务。
- `LiveKit` 只负责浏览器、RTC、房间、会话基础设施。
- Agent 型大模型封装为独立服务，优先提供 `WebSocket` 接口，可选提供 OpenAI 兼容 HTTP 接口。
- 编排层不直接在进程内加载重型 STT/TTS 模型依赖。

## 为什么这样拆分更适合当前仓库

当前仓库已经证明本地 `Whisper + CosyVoice` 推理链路可以工作，但现有形态更偏向离线 roundtrip 验证，而不是浏览器实时语音产品。

下一阶段的主要工程风险，并不是浏览器接麦克风本身，而是依赖耦合：

- `CosyVoice` 带有较重的 `torch`、`torchaudio`、CUDA 以及音频处理依赖。
- `LiveKit` 或会话编排服务本身并不需要这些重依赖。
- 如果把所有组件塞进同一个 Python 运行时，后续最容易卡在 Python 版本、PyTorch 版本、系统库、CUDA 兼容性上。

因此，最稳妥的方案不是单体式 agent 进程，而是服务隔离。

## 目标架构


```mermaid
flowchart TB
    subgraph LiveKit生态栈
        LKS[LiveKit Server\n媒体服务器\nGo 进程\nWebRTC + 房间 + 轨道转发]
        LKA[LiveKit Agents\nPython/TS 框架\n会话编排 + STT/LLM/TTS 插件生态]
    end
    
    subgraph 你的推理服务
        STT[Whisper STT 服务]
        TTS[CosyVoice TTS 服务]
        AGENT[Agent 服务]
    end
    
    subgraph 可选方案
        ORCH[自写编排服务\nFastAPI/WebSocket\n不依赖 LiveKit Agents 框架]
    end
    
    LKS <-->|LiveKit 协议| LKA
    LKS <-->|LiveKit 协议| ORCH
    LKA -->|HTTP/WS| STT
    LKA -->|HTTP/WS| TTS
    LKA -->|WS| AGENT
    ORCH -->|HTTP/WS| STT
    ORCH -->|HTTP/WS| TTS
    ORCH -->|WS| AGENT

```

```mermaid
flowchart LR
    U[浏览器前端\nMic + 播放器 + 转写界面] -->|加入房间 / 发布麦克风| LK[LiveKit 服务\nRTC + 房间 + 音频轨道转发]
    U <-->|会话元数据 / 鉴权| API[应用 API\n会话管理 + Token 服务]

    ORCH[会话编排服务\n半双工状态机\n轮次控制 + 路由] -->|以机器人身份加入房间| LK
    LK -->|用户音频轨道| ORCH
    ORCH -->|机器人音频轨道| LK
    ORCH -->|文本事件 / 评分 / 提示| API
    API -->|界面更新| U

    ORCH -->|音频分片 / 完整语句| STT[Whisper STT 服务\n优先 WS，兼容 HTTP]
    STT -->|中间转写 / 最终转写| ORCH

    ORCH -->|用户文本 + 上下文| AGENT[Agent 服务\nNanobot 风格\n主接口 WS，兼容 OpenAI HTTP]
    AGENT -->|回答文本 + 反馈元数据| ORCH

    ORCH -->|回答文本 / 风格 / 声音参数| TTS[CosyVoice TTS 服务\n第一阶段优先 HTTP]
    TTS -->|PCM / WAV / 流式音频| ORCH

    ORCH -->|指标 / Trace / 错误| OBS[可观测性\n日志 + 延迟 + 错误]
    STT --> OBS
    AGENT --> OBS
    TTS --> OBS
```

## 各服务职责

### 1. 浏览器前端

- 采集麦克风输入。
- 加入 `LiveKit` 房间并发布用户音频轨道。
- 播放机器人音频轨道。
- 展示转写文本、纠错提示、推荐表达和口语练习反馈。
- 发送会话控制指令，例如 `开始`、`停止`、`重试`、`下一题`、`打断`。

### 2. LiveKit 服务

- 提供 WebRTC 传输、房间管理、鉴权 token、重连、音频轨道转发。
- 将浏览器音频传输与模型推理解耦。
- 不直接承载 `Whisper` 或 `CosyVoice` 模型。

### 3. 会话编排服务

这是整个系统的核心业务服务。即使后续使用 `LiveKit Agents`，也建议保留这一层。

- 以机器人身份加入房间。
- 订阅用户音频轨道。
- 维护半双工会话状态机。
- 执行 VAD / 句尾判断，或者将其中一部分下沉给 STT 服务。
- 将用户语句发给 STT。
- 将识别文本通过 `WebSocket` 发给 Agent 服务。
- 将最终回答文本发给 TTS。
- 将生成的语音重新发布回房间。
- 将口语练习相关文本反馈推送给浏览器。

建议状态机至少包含：

- `idle`：空闲
- `listening`：听用户说话
- `transcribing`：识别中
- `thinking`：Agent 思考中
- `speaking`：机器人播报中
- `interrupted`：被用户或界面打断
- `error`：异常状态

### 4. Whisper STT 服务

- 独立运行 `faster-whisper` 或其他 Whisper 后端。
- 接收流式音频或整句音频。
- 可选内嵌 `VAD`，减少额外网络跳转。
- 输出内容包括：
  - 中间转写
  - 最终转写
  - 时间戳
  - 语言信息
  - 可用时提供置信度

建议演进方式：

- 第一阶段：整句级 HTTP 转写 + 本地 VAD
- 第二阶段：流式 `WebSocket` STT

### 5. Agent 服务

- 接收最终用户文本和当前会话上下文。
- 输出内容包括：
  - 机器人回答文本
  - 口语练习反馈元数据
  - 纠错建议
  - 可选的评分或 CEFR 风格等级提示

接口建议：

- 主接口：`WebSocket`
- 兼容接口：OpenAI 风格 `/v1/chat/completions`

这和你的目标一致：模型本质不是纯 LLM，但仍可以在需要时适配常见接口。

### 6. CosyVoice TTS 服务

- 独立运行 `CosyVoice` 推理。
- 接收文本和声音参数。
- 返回整段音频或流式音频块。
- 保持独立的 Python 与 `torch` 依赖栈。

建议演进方式：

- 第一阶段：同步 HTTP 返回完整音频
- 第二阶段：`WebSocket` 或 chunked HTTP 返回流式音频

## LiveKit Agents 与当前栈的匹配点和不匹配点

### 匹配点

- 浏览器接入、WebRTC、房间、会话基础设施非常匹配。
- 用户与机器人双方的参与者生命周期管理很匹配。
- 将来如果要做打断、轮次控制、多人房间，也比较匹配。
- Python 版本范围与当前 3.10 基线基本兼容。

### 不匹配点

- `CosyVoice` 不是 LiveKit 内建 TTS provider。
- 当前 `CosyVoice` 用法是本地模型直调，更偏离线推理，不是现成的 streaming provider。
- 如果把 `LiveKit Agents + Whisper + CosyVoice + torch/cu*` 全部塞进一个进程，会是当前阶段风险最高的做法。

### 建议结论

`LiveKit` 应该承担的是传输和会话基础设施角色，而不是承载 `Whisper` 和 `CosyVoice` 运行时。

如果后续使用 `LiveKit Agents`，也应主要把它定位成会话编排层，通过网络调用独立的 STT、TTS、Agent 服务，而不是把所有模型都塞进 LiveKit 的 Python 环境中。

## 接口契约规划

### STT 服务

最小可用 v1：

- `POST /v1/transcribe`
  - 输入：`wav`/`pcm`、`language`、`session_id`
  - 输出：`text`、`segments`、`duration_ms`

期望中的 v2：

- `WS /v1/stream`
  - 输入事件：`audio_chunk`、`flush`、`interrupt`
  - 输出事件：`partial_text`、`final_text`、`endpoint_detected`

### TTS 服务

最小可用 v1：

- `POST /v1/synthesize`
  - 输入：`text`、`voice_id` 或 prompt voice 参数、合成选项
  - 输出：`audio/wav` 或音频文件 URL

期望中的 v2：

- `WS /v1/synthesize`
  - 事件：`start`、`audio_chunk`、`done`、`cancel`

### Agent 服务

主接口：

- `WS /v1/session`
  - 客户端事件：`user_text`、`system_state`、`interrupt`
  - 服务端事件：`assistant_partial`、`assistant_final`、`feedback`、`tool_state`

兼容接口：

- `POST /v1/chat/completions`
  - OpenAI 兼容包装层，底层仍走同一套 agent 逻辑

### 应用 API

- `POST /v1/session`
- `POST /v1/token/livekit`
- `GET /v1/session/{id}`
- `POST /v1/session/{id}/control`

## 半双工对话时序

```mermaid
sequenceDiagram
    participant B as 浏览器
    participant L as LiveKit
    participant O as 编排服务
    participant S as STT
    participant A as Agent
    participant T as TTS

    B->>L: 发布麦克风音频轨道
    O->>L: 以机器人身份加入房间
    L->>O: 用户音频帧
    O->>O: VAD / 句尾判断
    O->>S: 发送完整语句或流式音频
    S-->>O: 最终转写文本
    O->>A: 用户文本 + 上下文（WS）
    A-->>O: 回答文本 + 反馈信息
    O->>T: 合成回答语音
    T-->>O: 返回音频数据
    O->>L: 发布机器人音频轨道
    L-->>B: 浏览器播放机器人语音
    O-->>B: 返回转写、纠错、评分、提示
```

## 环境隔离策略

这一部分是整个方案里最关键的内容，直接决定你担心的 Python / PyTorch / torchaudio / CUDA 冲突能不能被控制住。

### STT 运行时

- 单独 venv 或单独容器。
- 独立固定 `faster-whisper`、`ctranslate2`、音频依赖。
- 不安装 `CosyVoice` 相关重依赖。

### TTS 运行时

- 单独 venv 或单独容器。
- 保持当前已验证可运行的 `CosyVoice` 依赖组合。
- 独立固定 `torch`、`torchaudio`、CUDA 和模型相关包版本。
- 不把 `LiveKit` 或 Agent 依赖硬塞进这个环境。

### LiveKit / 编排运行时

- 单独 venv 或单独容器。
- 尽量保持轻量。
- 不直接 `import CosyVoice`。
- 仅通过网络调用 STT、TTS、Agent。

### Agent 运行时

- 单独 venv 或单独容器。
- 承载 nanobot 风格模型所需依赖。
- 可同时暴露 `WebSocket` 与 OpenAI 兼容 HTTP，但不与 STT/TTS 共用重型依赖。

## 推荐实施阶段

### Phase 0：先定接口契约

交付物：

- 固化 STT、TTS、Agent、应用 API 四类接口形状。
- 明确音频格式：
  - 浏览器上行：`opus`（走 WebRTC）
  - 内部 STT 输入：`pcm16` 或 `wav`
  - TTS 输出：`pcm16` 或 `wav`
- 明确 `session_id`、`trace_id`、`request_id` 规则。

完成标准：

- 所有服务接口都有文字定义并完成评审。

### Phase 1：Whisper 服务化

交付物：

- `Whisper` 服务，先提供简单 HTTP 转写接口。
- 本地 CLI 或测试脚本，验证服务可对现有样例完成转写。

完成标准：

- 现有 roundtrip 样例可以通过网络调用完成转写，而不再依赖进程内直接导入 `WhisperModel`。

### Phase 2：CosyVoice 服务化

交付物：

- `CosyVoice` 服务，先提供 HTTP 合成接口。
- 健康检查与模型预热接口。

完成标准：

- 当前本地 TTS 调用可以被网络请求替换，并返回有效音频。

### Phase 3：先完成无浏览器的编排链路

交付物：

- 半双工会话状态机。
- `STT -> Agent -> TTS` 的网络调用链路。
- 基于本地文件或 CLI 的端到端验证。

完成标准：

- 一句输入可以在编排服务中跑完整链路，并且编排层不再直接加载任意模型依赖。

### Phase 4：接入 LiveKit 浏览器传输

交付物：

- 浏览器加入房间并发布麦克风。
- 机器人参与者加入房间并接收用户音频。
- 机器人生成语音可回传到浏览器播放。

完成标准：

- 浏览器可以完成至少一轮半双工口语练习对话。

### Phase 5：接入 Agent WebSocket 接口

交付物：

- 编排服务通过 `WebSocket` 与 nanobot 风格 Agent 服务通信。
- 浏览器同时收到文本反馈与语音反馈。

完成标准：

- 一轮口语练习能返回：转写、Agent 反馈、合成语音。

### Phase 6：体验与稳定性完善

交付物：

- 打断按钮
- 重试 / 重播
- 会话历史
- 延迟与错误监控
- 回退策略与异常处理

完成标准：

- 系统可稳定支撑重复的浏览器会话测试。

## 延迟目标

对于半双工口语练习应用，第一版合理目标如下：

- VAD / 句尾判定：用户停止说话后 `< 400ms`
- STT 最终文本：`< 600ms`
- Agent 输出第一段有效文本：`< 800ms`
- TTS 首段可播放音频：`< 800ms`
- 从用户说完到机器人开始播报：第一版控制在 `1.5 - 2.5s`

这个目标对口语练习场景是可接受的，第一阶段不必追求全双工级别的极低延迟。

## 风险与规避方案

### 风险 1：`CosyVoice` 环境冲突

规避：

- `CosyVoice` 必须独立运行时。
- 编排服务和 LiveKit 服务不得直接 `import CosyVoice`。

### 风险 2：浏览器自动播放与音频权限问题

规避：

- 前端要求用户先进行一次显式交互。
- 将播放行为绑定在明确的界面动作后。

### 风险 3：STT 句尾判断不自然

规避：

- 第一阶段先用简单 VAD 和固定静音阈值。
- 只有在体验确实不够时，再引入更复杂的 turn detection。

### 风险 4：Agent 输出过慢或过长

规避：

- 将“口语反馈”与“播报文本”分开。
- 控制语音播报文本长度。
- 更详细的反馈放在前端文本面板，不强制全部读出来。

### 风险 5：过早把 LiveKit 用得过重

规避：

- 保持编排层接口对传输方式无感。
- 早期开发时保留直接用普通 WebSocket 跑同一套编排逻辑的能力。

## 推荐构建顺序

如果现在立刻开始实施，建议顺序如下：

1. 先冻结网络接口契约。
2. 将 `Whisper` 服务化。
3. 将 `CosyVoice` 服务化。
4. 在不依赖浏览器和 RTC 的前提下完成编排链路。
5. 接入 `LiveKit` 作为浏览器传输层。
6. 接入 Agent `WebSocket`。
7. 完善口语练习反馈与前端交互。

## 最终建议

不要把 `LiveKit Agents` 当成 `Whisper` 和 `CosyVoice` 的运行容器。

更合适的分工是：

- `LiveKit`：负责浏览器、RTC、房间、会话基础设施
- 编排服务：负责业务状态机、轮次控制、服务路由
- `Whisper` 服务：负责 STT
- `CosyVoice` 服务：负责 TTS
- nanobot 风格 Agent 服务：负责口语练习反馈与回答生成

这个架构最符合当前仓库现状，也最能规避 Python、PyTorch 和音频依赖冲突，同时给后续从半双工口语练习 MVP 演进到更复杂 RTC 产品预留空间。
