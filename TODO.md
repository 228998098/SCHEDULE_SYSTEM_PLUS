# TODO

## ✅ 已完成 — Phase 1-4 排班引擎

- [x] Phase 1: ConflictDetector + DFS回溯 + 同时段互斥
- [x] Phase 2: RotationPool + Fairness重构 + V2迁移
- [x] Phase 3: autoSchedule 多日排班 + FairnessAlert (折中方案)
- [x] Phase 4: 周末加成 + 连续值班 + 替补推荐 + CustomStatusTemplate
- [x] 13 个匹配逻辑专项测试 + 7 个多日排班测试

## ✅ 已完成 — Phase 7: 数据进出（Excel 导入导出）

- [x] importPersonnel — Excel 解析 + 列名映射 + 校验 + 状态映射
- [x] exportPersonnel — 人员导出 .xlsx（中文表头 8 列）
- [x] exportStatistics — 统计报表键值对导出
- [x] import_export_test.dart — 7 个测试（normal/invalid/empty/status_mapping/exports/roundtrip/statistics）

## ✅ 已完成 — Phase 8: 体验补齐

- [x] 轮换池页面接入主导航菜单（app_navigation_bar.dart + app_router.dart）
- [x] 哨位管理搜索/筛选功能（posts_page.dart：搜索框 + 必设下拉 + 清除筛选）
- [x] CustomStatusTemplateRepository 抽象接口 + SQLite 实现
- [x] V4 数据库迁移（custom_status_templates 表）
- [x] init_providers 注册 customStatusTemplateRepositoryProvider

## ✅ 已完成 — Phase 9: 交付收尾

- [x] Dashboard 空状态补丁（_EmptyStateGuide 引导卡片）
- [x] Scheduling 整月无数据提示（_EmptySchedulePrompt + _isSchedulesEmpty）
- [x] flutter build windows --release 验证（成功）
- [x] CHANGELOG.md 版本历史（v1.0.0 / v1.1.0 / v1.2.0）

## 低优先级

- [ ] 快速操作按钮/统计数据接入真实功能
- [ ] requireDifferentRanks 约束接入
- [ ] CustomStatusTemplate Provider / UI 页面

## 验证

- [x] `flutter analyze` — 0e / 0w / 8i ✅
- [x] `flutter test` — 71/71 ✅
- [x] `flutter build windows --release` ✅
