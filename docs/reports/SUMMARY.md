# 迁移摘要（当前版）

## 一句话结论

仓库已完成 CosyVoice3 迁移的资源与环境铺设，但还未完成可执行链路切换，当前默认测试仍是 GSV。

## 当前进度

- 已完成：模型下载、CosyVoice 源码拉取、Python 3.10 约束、CUDA 12.1 对齐的 PyTorch 源配置
- 未完成：CosyVoice 依赖补齐、CosyVoice 测试脚本、CosyVoice 运行脚本、默认入口切换

## 目前可工作的路径

- GSV 回退链路：`./run_validation.sh`

## 目前不可工作的路径

- CosyVoice 导入：`from cosyvoice.cli.cosyvoice import AutoModel`（缺依赖）

## 建议执行顺序

1. 补齐 CosyVoice 依赖，先打通 `AutoModel` import
2. 新建 `tests/cosyvoice_test_suite.py`（从现有集成测试改造）
3. 新建 `run_cosyvoice.sh`（最小闭环：加载+合成+保存）
4. 再做 STT+WER round-trip 与文档默认入口切换

## 关键文档

- 目标方案：`COSYVOICE3_MIGRATION_GUIDE.md`
- 当前状态：`STATUS.md`
- 分阶段计划：`PLAN.md`
