#!/bin/bash
set -e

echo "启用 HF 加速..."
export HF_HUB_ENABLE_HF_TRANSFER=1
export HF_HUB_ENABLE_XET=1

echo "下载中文 alignment 模型..."
uv run hf download jonatasgrosman/wav2vec2-large-xlsr-53-chinese-zh-cn \
  --local-dir models/whisperx/align/zh

echo "下载日语 alignment 模型..."
uv run hf download jonatasgrosman/wav2vec2-large-xlsr-53-japanese \
  --local-dir models/whisperx/align/ja

echo "下载 Pyannote VAD..."
uv run hf download pyannote/voice-activity-detection \
  --local-dir models/whisperx/vad/pyannote

echo "下载 Diarization 模型（预留）..."
uv run hf download pyannote/speaker-diarization-community-1 \
  --local-dir models/whisperx/diarization/pyannote

echo "下载 Silero VAD（备用）..."
mkdir -p models/whisperx/vad/silero
cd models/whisperx/vad/silero
wget -q --show-progress https://github.com/snakers4/silero-vad/raw/master/src/silero_vad/data/silero_vad.onnx -O silero_vad.onnx

echo "✅ 所有模型下载完成！"
