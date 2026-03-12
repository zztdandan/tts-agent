# 项目状态报告（CosyVoice3 迁移）

更新时间：当前仓库快照

## 已完成

1. 基础资源
   - `CosyVoice/` 源码已拉取
   - `models/Fun-CosyVoice3-0.5B/` 关键模型文件已就位
   - `models/gsv/` 仍保留（回退用）

2. 运行环境基础
   - Python 版本约束已调整到 `>=3.10,<3.11`
   - `.python-version` 为 `3.10`
   - `torch/torchaudio` 已使用 `cu121` 源
   - `sox` 与 `libsox-dev` 已安装

3. 文档基础
   - 已有完整迁移指南：`COSYVOICE3_MIGRATION_GUIDE.md`

## 未完成（当前阻塞）

1. CosyVoice 依赖未补齐
   - 现状：`from cosyvoice.cli.cosyvoice import AutoModel` 仍失败
   - 已确认报错：缺失 `hyperpyyaml`（仅是首个缺失依赖）

2. 测试链路仍是 GSV
   - `tests/integration_test_suite.py` 为 GSV 方案
   - `run_validation.sh` 仍传入 `--gsv-models-dir` 等参数

3. CosyVoice 专用脚本缺失
   - `tests/cosyvoice_test_suite.py` 未创建
   - `run_cosyvoice.sh` 未创建

## 风险与注意事项

1. `CosyVoice/third_party/Matcha-TTS/data` 为外部软链，当前主机目标路径不存在
2. `models/CosyVoice-ttsfrd/` 尚未准备（可先用 wetext，不阻塞最小可用链路）
3. 迁移期间请避免删除 GSV 资产，确保可回滚

## 下一里程碑（完成标准）

1. `AutoModel` 成功导入并能加载本地模型目录
2. 新增 `tests/cosyvoice_test_suite.py` 并可产出音频
3. 新增 `run_cosyvoice.sh`，一键跑通“加载->合成->落盘”
4. README 默认路径切换到 CosyVoice，GSV 作为 fallback
