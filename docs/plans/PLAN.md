# CosyVoice3 迁移实施计划（执行版）

## 目标

将仓库默认 TTS 路径从 GSV 切换为 Fun-CosyVoice3-0.5B-2512，保留 GSV 作为回退链路。

## Phase 1：环境与依赖打通

### 交付标准

- `PYTHONPATH="CosyVoice:CosyVoice/third_party/Matcha-TTS" uv run python -c "from cosyvoice.cli.cosyvoice import AutoModel"` 成功

### 任务

1. 用 `uv` 补齐 CosyVoice 运行所需依赖（以 `CosyVoice/requirements.txt` 为基线，优先最小可运行集）
2. 解决导入阶段缺失包（当前已知：`hyperpyyaml`）
3. 确认本地模型目录可被 `AutoModel(model_dir='models/Fun-CosyVoice3-0.5B')` 识别

## Phase 2：最小可用链路（TTS）

### 交付标准

- 能生成至少一条 `outputs/*.wav`，且播放非静音

### 任务

1. 新建 `run_cosyvoice.sh`
2. 新建 `tests/cosyvoice_test_suite.py`（先只做 TTS 生成校验）
3. 固化最小参数（文本、prompt、输出路径）

## Phase 3：质量回归链路（Round-trip）

### 交付标准

- CosyVoice 版 round-trip（TTS->STT->WER）可执行并有指标输出

### 任务

1. 在 CosyVoice 测试脚本接入 faster-whisper
2. 复用或迁移 `metrics.csv` 产物格式
3. 给出 WER 阈值与失败判定

## Phase 4：默认入口切换

### 交付标准

- README 默认命令与脚本切到 CosyVoice
- GSV 仅作为 fallback 文档

### 任务

1. 更新 README 运行示例
2. 标注 GSV 回退命令
3. 清理“已完成/未完成”状态文档
