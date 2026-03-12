# Fun-CosyVoice3-0.5B-2512 迁移完整指南

> 说明：本文档描述的是目标迁移方案（Target State），实际落地进度请以 `STATUS.md` 和 `MIGRATION_SUMMARY.md` 为准。

## 🎯 核心结论

### ✅ 可以替换 GSV-TTS
**Fun-CosyVoice3 完全适合替换 GSV**，且能力更强：
- ✅ 基于 LLM，生成质量更稳定
- ✅ 支持 9 种语言 + 18+ 中文方言
- ✅ Zero-shot 语音克隆效果更好
- ✅ 支持流式推理（150ms 延迟）
- ✅ 19.8k stars，社区活跃

### ⚠️ 主要挑战
1. **Python 版本**: 需要 Python 3.10（项目已切到 3.10）
2. **模型大小**: 约 9.75GB（比 GSV 大 5 倍）
3. **系统依赖**: 需要安装 sox 和 libsox-dev
4. **CUDA**: 推荐 12.1（当前驱动 12.x 需注意兼容）

---

## 📦 需要下载的所有文件

### 1. 主模型文件 (9.75 GB)

**下载地址**: `https://huggingface.co/FunAudioLLM/Fun-CosyVoice3-0.5B-2512`

**放置位置**: `models/Fun-CosyVoice3-0.5B/`

**必需文件清单**:

| 文件名 | 大小 | 说明 |
|--------|------|------|
| `llm.pt` | 2.02 GB | LLM 主模型（文本→语义） |
| `llm.rl.pt` | 2.02 GB | RL 强化学习优化模型 |
| `flow.pt` | 1.33 GB | Flow matching 解码器 |
| `flow.decoder.estimator.fp32.onnx` | 1.33 GB | ONNX 格式解码器 |
| `speech_tokenizer_v3.onnx` | 969 MB | 语音分词器 |
| `speech_tokenizer_v3.batch.onnx` | 969 MB | 批量语音分词器 |
| `hift.pt` | 83.2 MB | HiFi-GAN 声码器 |
| `campplus.onnx` | 28.3 MB | 说话人编码器 |
| `cosyvoice3.yaml` | 6.93 kB | 模型配置 |
| `config.json` | 2 B | HuggingFace 配置 |

**下载方法**:

```bash
# 方法1: 使用 huggingface-cli (推荐)
pip install huggingface-hub
huggingface-cli download FunAudioLLM/Fun-CosyVoice3-0.5B-2512 \
  --local-dir models/Fun-CosyVoice3-0.5B \
  --local-dir-use-symlinks False

# 方法2: 使用 Python
python -c "
from huggingface_hub import snapshot_download
snapshot_download(
    'FunAudioLLM/Fun-CosyVoice3-0.5B-2512',
    local_dir='models/Fun-CosyVoice3-0.5B',
    local_dir_use_symlinks=False
)
"
"uv run python - <<'PY'
from huggingface_hub import snapshot_download

snapshot_download(
    repo_id="FunAudioLLM/Fun-CosyVoice3-0.5B-2512",
    local_dir="models/Fun-CosyVoice3-0.5B",
)
PY"

# 方法3: 手动下载 (弱网环境)
# 1. 访问 https://huggingface.co/FunAudioLLM/Fun-CosyVoice3-0.5B-2512/tree/main
# 2. 下载所有文件
# 3. 放入 models/Fun-CosyVoice3-0.5B/
```

### 2. 可选: ttsfrd 资源 (文本归一化增强)

**下载地址**: `https://huggingface.co/FunAudioLLM/CosyVoice-ttsfrd`

**放置位置**: `models/CosyVoice-ttsfrd/`

**文件**:
- `resource.zip` - 资源文件
- `ttsfrd-0.4.2-cp310-cp310-linux_x86_64.whl` - Python 3.10 wheel
- `ttsfrd_dependency-0.1-py3-none-any.whl` - 依赖包

**注意**:
- 如果不安装，会自动使用 wetext 作为替代
- wheel 包是 Python 3.10 版本；当前项目已切到 3.10，可直接尝试安装或按需跳过

### 3. CosyVoice 源代码

**下载**:
```bash
git clone --recursive https://github.com/FunAudioLLM/CosyVoice.git
# 或下载 zip 解压到项目根目录
```

**放置位置**: 项目根目录下的 `CosyVoice/` 文件夹

---

## 🔧 环境配置

### 1. Python 版本降级

**当前**: Python 3.10  
**需要**: Python 3.10

**解决方案**:

```bash
# 方法1: 使用 conda (推荐)
conda create -n qwen-tts-cosyvoice python=3.10 -y
conda activate qwen-tts-cosyvoice

# 方法2: 使用 pyenv
pyenv install 3.10.13
pyenv local 3.10.13

# 验证版本
python --version  # 应显示 Python 3.10.x
```

### 2. 系统依赖安装

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y sox libsox-dev

# CentOS/RHEL/Fedora
sudo yum install -y sox sox-devel

# 验证安装
sox --version
```

### 3. Python 依赖

**创建新的依赖文件** `requirements-cosyvoice.txt`:

```
# 基础依赖 (保留)
torch==2.3.1
torchaudio==2.3.1
numpy==1.26.4
scipy
soundfile
jiwer
requests

# CosyVoice 核心依赖
transformers==4.51.3
accelerate>=0.24.0
hydra-core
omegaconf
lightning
pydub
wetext-processing
inflect
pyyaml
onnxruntime-gpu
pyworld

# 其他
modelscope
conformer
tensorboard
tqdm
grpcio
grpcio-tools
fastapi
uvicorn
```

**安装命令**:
```bash
# 安装 PyTorch CUDA 12.1 版本
pip install torch==2.3.1 torchaudio==2.3.1 --index-url https://download.pytorch.org/whl/cu121

# 安装其他依赖
pip install -r requirements-cosyvoice.txt

# 安装 CosyVoice (从源码)
cd CosyVoice
pip install -e .
cd ..
```

### 4. 设置 Python 路径

```bash
# 添加到 ~/.bashrc 或 ~/.zshrc
export PYTHONPATH="${PWD}/CosyVoice:${PWD}/CosyVoice/third_party/Matcha-TTS:${PYTHONPATH}"
```

---

## 📂 最终目录结构

```
qwen-tts-test/
├── models/
│   ├── faster-whisper-small/      # 现有 STT 模型 (复用)
│   ├── gsv/                       # 保留 GSV (不删除)
│   ├── Fun-CosyVoice3-0.5B/       # 新增 CosyVoice3
│   │   ├── llm.pt                 # 2.02 GB
│   │   ├── llm.rl.pt              # 2.02 GB
│   │   ├── flow.pt                # 1.33 GB
│   │   ├── speech_tokenizer_v3.onnx  # 969 MB
│   │   ├── hift.pt                # 83.2 MB
│   │   ├── campplus.onnx          # 28.3 MB
│   │   ├── cosyvoice3.yaml
│   │   └── config.json
│   └── CosyVoice-ttsfrd/          # 可选
│       └── resource.zip
├── CosyVoice/                     # CosyVoice 源代码
│   ├── cosyvoice/
│   ├── third_party/
│   └── requirements.txt
├── data/references/
│   ├── my_voice_32k.wav           # 可复用
│   └── prompt_32k.wav             # 可复用（但建议录制新 prompt）
├── tests/
│   ├── integration_test_suite.py  # GSV 测试
│   └── cosyvoice_test_suite.py    # 新增 CosyVoice 测试
├── pyproject.toml                 # 更新依赖
├── requirements-cosyvoice.txt     # 新增依赖文件
└── run_cosyvoice.sh               # 新增运行脚本
```

---

## 💻 使用示例

### 基础用法

```python
import sys
sys.path.append('CosyVoice/third_party/Matcha-TTS')

from cosyvoice.cli.cosyvoice import AutoModel
import torchaudio

# 加载模型 (离线模式)
cosyvoice = AutoModel(
    model_dir='models/Fun-CosyVoice3-0.5B',
    load_jit=False,      # 禁用 JIT 编译
    load_trt=False       # 禁用 TensorRT
)

# 打印采样率
print(f"Sample rate: {cosyvoice.sample_rate}")  # 通常是 22050 或 24000

# Zero-shot 语音克隆
text = "语音合成技术可以将文本转换为自然流畅的语音。"
prompt_text = "希望你以后能够做的比我还好呦。"
prompt_wav = "data/references/my_voice_32k.wav"

for i, result in enumerate(cosyvoice.inference_zero_shot(
    text,
    prompt_text,
    prompt_wav,
    stream=False
)):
    torchaudio.save(
        f'output_{i}.wav',
        result['tts_speech'],
        cosyvoice.sample_rate
    )
    print(f"Generated {i+1} audio segment")
```

### 跨语言克隆

```python
# 用中文音频生成英文语音
for i, result in enumerate(cosyvoice.inference_cross_lingual(
    'Hello, this is a test of cross-lingual voice cloning.',
    prompt_wav,
    stream=False
)):
    torchaudio.save(
        f'cross_lingual_{i}.wav',
        result['tts_speech'],
        cosyvoice.sample_rate
    )
```

### 指令控制 (情感/语速)

```python
# 使用指令控制语速和情感
for i, result in enumerate(cosyvoice.inference_instruct2(
    "今天天气真不错，我们一起去公园散步吧！",
    "请用欢快的语气和较快的语速说。",
    prompt_wav,
    stream=False
)):
    torchaudio.save(
        f'instruct_{i}.wav',
        result['tts_speech'],
        cosyvoice.sample_rate
    )
```

### 发音修复 (细粒度控制)

```python
# 使用音素标记修复发音
text_with_phonemes = "高管也通过电话、短信、微信等方式对报道[j][ǐ]予好评。"

for i, result in enumerate(cosyvoice.inference_zero_shot(
    text_with_phonemes,
    prompt_text,
    prompt_wav,
    stream=False
)):
    torchaudio.save(
        f'hotfix_{i}.wav',
        result['tts_speech'],
        cosyvoice.sample_rate
    )
```

---

## 🔄 与现有资源的匹配

### ✅ 可以复用的资源

| 资源 | 位置 | 说明 |
|------|------|------|
| my_voice_32k.wav | data/references/ | ✅ 可直接复用 |
| prompt_32k.wav | data/references/ | ✅ 可用，但建议录制新 prompt |
| faster-whisper-small | models/ | ✅ STT 保持不变 |
| PyTorch | .venv | ⚠️ 需降级到 2.3.1 |
| CUDA | 系统 | ⚠️ 建议 12.1，当前 12.x 驱动需适配 |

### ❌ 需要替换的资源

| 资源 | 说明 |
|------|------|
| gsv-tts-lite 包 | 移除，改用 CosyVoice |
| models/gsv/ | 保留但不使用 |
| Python 3.12 | 降级到 3.10 |

### 📝 建议录制的 Prompt

**当前 prompt**: "只清安装缓存"（4.5秒）  
**建议 prompt**: 更长、更丰富的文本

**推荐录制内容**（6-10秒）:
```
"语音合成技术发展迅速，现在可以生成非常自然的语音。
 这项技术在很多领域都有广泛的应用，效果非常出色。"
```

**录制要求**:
- 清晰、无噪音
- 自然流畅
- 包含多种韵律（陈述、停顿）
- 采样率不限（CosyVoice 会自动处理）

---

## 🚀 迁移步骤

### Step 1: 环境准备

```bash
# 1. 备份当前环境
cp -r .venv .venv.backup.gsv

# 2. 安装系统依赖
sudo apt-get install -y sox libsox-dev

# 3. 创建 Python 3.10 环境
conda create -n qwen-tts-cv3 python=3.10 -y
conda activate qwen-tts-cv3

# 4. 安装 PyTorch CUDA 12.1
pip install torch==2.3.1 torchaudio==2.3.1 --index-url https://download.pytorch.org/whl/cu121
```

### Step 2: 下载模型

```bash
# 创建模型目录
mkdir -p models/Fun-CosyVoice3-0.5B

# 下载模型 (在有网络的机器上)
huggingface-cli download FunAudioLLM/Fun-CosyVoice3-0.5B-2512 \
  --local-dir models/Fun-CosyVoice3-0.5B \
  --local-dir-use-symlinks False

# 验证文件
ls -lh models/Fun-CosyVoice3-0.5B/
```

### Step 3: 下载 CosyVoice 代码

```bash
git clone --recursive https://github.com/FunAudioLLM/CosyVoice.git

# 如果子模块失败
cd CosyVoice
git submodule update --init --recursive
```

### Step 4: 安装依赖

```bash
# 安装 Python 依赖
pip install transformers==4.51.3 accelerate pydub wetext-processing inflect pyyaml
pip install hydra-core omegaconf lightning modelscope conformer
pip install onnxruntime-gpu pyworld tensorboard tqdm

# 安装 CosyVoice
pip install -e ./CosyVoice
```

### Step 5: 测试

```bash
python -c "
import sys
sys.path.append('CosyVoice/third_party/Matcha-TTS')
from cosyvoice.cli.cosyvoice import AutoModel

cosyvoice = AutoModel(model_dir='models/Fun-CosyVoice3-0.5B')
print('Model loaded successfully!')
print(f'Sample rate: {cosyvoice.sample_rate}')
"
```

### Step 6: 创建新的测试脚本

```bash
# 复制并修改现有测试脚本
cp tests/integration_test_suite.py tests/cosyvoice_test_suite.py

# 编辑 cosyvoice_test_suite.py，替换 GSV 相关代码为 CosyVoice
```

---

## 🎯 预期效果

### 生成质量
- **稳定性**: 几乎 100% 成功（vs GSV 的 50-70%）
- **自然度**: 业界顶尖水平
- **WER**: 预期 < 0.05（vs GSV 目标 0.1）
- **克隆相似度**: 比 GSV 更高

### 性能
- **推理速度**: RTF ~0.1（10秒音频需1秒生成）
- **首包延迟**: 支持流式，150ms
- **显存占用**: 2-3GB（比 GSV 略高）

---

## ⚠️ 常见问题和解决方案

### Q1: Python 3.12 无法使用 CosyVoice
**A**: CosyVoice 官方仅支持 Python 3.10。必须使用 conda/pyenv 创建 3.10 环境。

### Q2: CUDA 12.8 兼容性
**A**: 安装 PyTorch CUDA 12.1 版本即可，它能与 CUDA 12.8 驱动兼容。

### Q3: 模型下载太慢/失败
**A**: 使用镜像源或手动下载:
```bash
# 使用 ModelScope 镜像
modelscope download --model FunAudioLLM/Fun-CosyVoice3-0.5B-2512
```

### Q4: sox 安装失败
**A**: 从源码编译或安装预编译包:
```bash
# Ubuntu/Debian
sudo apt-get install sox libsox-dev libsox-fmt-all
```

### Q5: 内存不足 (OOM)
**A**: 
- 使用半精度推理: `torch.float16`
- 减少 batch size
- 关闭不必要的进程

### Q6: ttsfrd 安装失败
**A**: 跳过 ttsfrd，使用 wetext 替代（功能相似，效果略差）

---

## 📊 对比总结

| 方面 | GSV-TTS-Lite | Fun-CosyVoice3-0.5B | 建议 |
|------|--------------|---------------------|------|
| **稳定性** | ⚠️ 不稳定 | ✅ 非常稳定 | 强烈建议迁移 |
| **效果** | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | 强烈建议迁移 |
| **多语言** | 中英 | 9+ 语言 | 如果需要多语言，必须迁移 |
| **流式** | ❌ | ✅ | 如果需要实时，必须迁移 |
| **模型大小** | 1.5 GB | 9.75 GB | 存储充足时建议迁移 |
| **Python 版本** | 3.8-3.12 | 3.10 | 可以创建子环境 |
| **复杂度** | 低 | 中等 | 值得投入 |

---

## ✅ 最终建议

### 强烈建议迁移，如果：
- ✅ 需要稳定、高质量的 TTS 生成
- ✅ 需要多语言/方言支持
- ✅ 需要流式推理能力
- ✅ 可以准备 Python 3.10 环境
- ✅ 有足够的存储空间 (10GB+)

### 暂缓迁移，如果：
- ⚠️ 必须使用 Python 3.12 且无法创建子环境
- ⚠️ 存储空间不足 (< 10GB)
- ⚠️ 当前 GSV 已满足需求且不想投入迁移成本

---

## 📞 参考资源

- **官方文档**: https://funaudiollm.github.io/cosyvoice3/
- **HuggingFace**: https://huggingface.co/FunAudioLLM/Fun-CosyVoice3-0.5B-2512
- **GitHub**: https://github.com/FunAudioLLM/CosyVoice
- **论文**: arxiv:2505.17589 (CosyVoice 3.0)

---

**结论**: Fun-CosyVoice3-0.5B-2512 完全可以替换 GSV-TTS，是一个值得投入的重大升级。
