# Fun-CosyVoice3 迁移进度摘要

## 总体结论

迁移方向已确定，资源层面基本完成，执行层面尚未打通。

## 已完成

1. `COSYVOICE3_MIGRATION_GUIDE.md` 已提供完整目标方案
2. `CosyVoice/` 源码已在仓库
3. `models/Fun-CosyVoice3-0.5B/` 关键模型文件已下载
4. Python 约束已切到 `>=3.10,<3.11`
5. `sox/libsox-dev` 已可用

## 未完成

1. CosyVoice 依赖未补齐，`AutoModel` 导入失败
2. CosyVoice 专用测试/运行脚本未建立
3. 根目录默认运行入口仍以 GSV 为主

## 当前阻塞

- 首个已确认缺失依赖：`hyperpyyaml`
- 仍需要补齐 CosyVoice 相关运行依赖

## 下一步（建议顺序）

1. 先补齐依赖，确保 `AutoModel` 导入成功
2. 再落地最小 CosyVoice 脚本（加载+合成+落盘）
3. 最后迁移 round-trip 测试和默认命令

## 参考

- 迁移指南：`COSYVOICE3_MIGRATION_GUIDE.md`
- 执行计划：`PLAN.md`
- 状态看板：`STATUS.md`
