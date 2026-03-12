# 今日工作总结（CosyVoice 迁移与验证）

日期：2026-03-03  
项目目录：`/home/base/repo/qwen-tts-test`

## 1) 这次到底做成了什么（先说结论）

1. 已把 CosyVoice 相关依赖纳入 `uv` 管理（根项目 `pyproject.toml` + `uv.lock`）。
2. 已完成 CosyVoice3 的本地模型加载验证（`AutoModel` 可成功加载 `models/Fun-CosyVoice3-0.5B`）。
3. 已建立 zero-shot 的 TTS -> STT 回环测试脚本，并实测通过。
4. 已将旧的 GSV 测试入口移除，避免干扰迁移判断。
5. 已新增更完整的 `.gitignore`，屏蔽常见污染文件（模型、输出、缓存、日志等）。

---

## 2) 给零基础的术语解释

- TTS（Text To Speech）：把文字变成语音。
- STT（Speech To Text）：把语音识别回文字。
- Zero-shot：不需要给目标说话人单独训练模型，只用一小段提示音频（prompt）就能克隆音色。
- 回环测试（round-trip）：`文本 -> TTS 语音 -> STT 文本`，再对比前后文本误差（WER）。
- WER（Word Error Rate）：识别误差率，越低越好，`0` 代表几乎完全一致。

---

## 3) 关键成果与证据

### A. 依赖与环境迁移（uv）

- 已补齐 CosyVoice 运行所需核心依赖：`hyperpyyaml`、`modelscope`、`lightning`、`wetext`、`pyworld`、`onnx`、`grpcio`、`fastapi` 等。
- 为兼容 `pyworld` 对 `pkg_resources` 的依赖，已固定 `setuptools<81`。

### B. 模型加载成功

- 验证命令可成功执行（简化描述）：
  - `PYTHONPATH="CosyVoice:CosyVoice/third_party/Matcha-TTS" uv run python -c "from cosyvoice.cli.cosyvoice import AutoModel; ..."`
- 结果：模型加载成功，采样率 `24000`。

### C. zero-shot 回环测试成功

- 入口脚本：`run_cosyvoice.sh`（内部调用 `run_validation.sh`）
- 测试脚本：`tests/cosyvoice_roundtrip.py`
- 结果文件：
  - 音频：`outputs/cosyvoice/zero_shot_loop.wav`
  - 指标：`outputs/cosyvoice/roundtrip_metrics.csv`
- 本次实测结果：
  - 目标文本：`语音合成和语音识别已经可以在本地稳定运行。`
  - 识别文本：`语音合成和语音识别已经可以在本地稳定运行`
  - WER：`0.0`

---

## 4) 这次新建/修改了哪些关键文件

- `pyproject.toml`：补齐 CosyVoice 依赖、pytest 范围配置。
- `uv.lock`：依赖锁文件已同步。
- `tests/cosyvoice_roundtrip.py`：新增回环验证脚本。
- `run_validation.sh`：改为 CosyVoice3 round-trip 默认入口。
- `run_cosyvoice.sh`：新增快捷运行脚本。
- `.gitignore`：强化忽略规则，避免仓库被模型/缓存/输出污染。
- 删除旧测试入口：
  - `tests/integration_test_suite.py`
  - `tests/test_unit.py`

---

## 5) 过程中踩过的坑（你以后可直接避开）

1. `hyperpyyaml` 缺失会导致 `AutoModel` 导入失败。  
2. `pyworld` 依赖 `pkg_resources`，若 `setuptools` 版本过新可能报错。  
3. 若机器上 ONNX Runtime 没有 CUDA Provider，会退化到 CPU Provider（不影响功能验证，但会影响速度）。  
4. prompt 文本过长、目标文本过短时，CosyVoice 会给出质量警告（不是致命错误）。

---

## 6) 你现在怎么复现今天的成功结果（一步到位）

```bash
uv sync
./run_cosyvoice.sh
```

如果要自定义参数（示例）：

```bash
MODEL_DIR=models/Fun-CosyVoice3-0.5B \
PROMPT_WAV=data/references/prompt_32k.wav \
PROMPT_TEXT='You are a helpful assistant.<|endofprompt|>只清安装缓存' \
TTS_TEXT='你好，这是一条新的测试文本。' \
STT_MODEL=models/faster-whisper-small \
DEVICE=cpu \
COMPUTE_TYPE=int8 \
MAX_WER=0.6 \
./run_cosyvoice.sh
```

---

## 7) 当前状态评估（给你做“保存成果”决策）

- 功能状态：**可用**（已完成一次成功回环，WER=0）。
- 工程状态：**可保存**（脚本、依赖、验证产物齐全）。
- 仓库卫生：**已加强**（`.gitignore` 已扩展，减少误提交风险）。

如果你准备保存今天成果，建议保存时重点保留：脚本、文档、`pyproject.toml`、`uv.lock`，不要把模型与输出二进制一起提交。
