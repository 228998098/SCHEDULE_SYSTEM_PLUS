# Architecture Decisions

## DEC-001: 选择 Clean Architecture 分层
**日期**: 2026-05-10  
**决定**: 采用 presentation / domain / data / core 四层 Clean Architecture  
**原因**: 旧项目已验证该架构可行；domain 层保持纯 Dart 不依赖框架，方便测试和未来扩展  
**影响**: 所有功能必须遵循依赖方向：presentation → domain ← data

## DEC-002: Repository 接口双实现预留
**日期**: 2026-05-10  
**决定**: Repository 接口定义在 domain 层，data 层实现 SQLite，未来可新增 HTTP 实现  
**原因**: 当前只做桌面端 SQLite，但设计上不锁死，未来加 Web 服务端时数据层切换零成本  
**影响**: 每个 Repository 都有 abstract 接口 + 一个 Impl

## DEC-003: OLED Command Center 暗色主题
**日期**: 2026-05-10  
**决定**: 从浅色海军蓝改为纯黑 OLED 暗色主题（#0A0A0A 背景 + #00B4D8 青蓝霓虹）  
**原因**: ui-ux-pro-max 推荐 + frontend-design 倾向于暗色数据面板，更符合「指挥中心」概念  
**影响**: 所有后续页面和组件沿用此暗色体系

## DEC-004: JetBrains Mono + IBM Plex Sans 字体
**日期**: 2026-05-10  
**决定**: 使用 google_fonts 包运行时加载 JetBrains Mono（标题/数据）+ IBM Plex Sans（正文）  
**原因**: ui-ux-pro-max 推荐 Developer Mono 搭配；JetBrains Mono 等宽数字优于 Fira Code  
**影响**: 首次运行需要网络下载字体（google_fonts 自动缓存）

## DEC-005: 五层排班算法
**日期**: 2026-05-10  
**决定**: 排班引擎分五层递进：数据准备 → 固定分配 → 贪心填充 → 回溯冲突 → 极限兜底  
**原因**: 保证「哨位必须填满」的硬约束在任何极端情况下都能满足  
**影响**: 排班服务在 domain 层实现，纯业务逻辑，可独立测试

## DEC-006: 多 Agent 并行 Phase 3
**日期**: 2026-05-10  
**决定**: Phase 3 UI 页面拆为 3 个独立子阶段（3a/3b/3c），可由 3 个 Agent 并行执行  
**原因**: 3 个子阶段互相无文件依赖，可最大化并行效率  
**影响**: 实现计划 Phase 3 标注为 3 并行
