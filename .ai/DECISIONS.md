# Architecture Decisions

记录架构、技术选型和重大设计决策。

## 决策记录

| ID | 日期 | 决策 | 原因 | 替代方案 |
|----|------|------|------|----------|
| AD001 | 2026-05-10 | Clean Architecture 四层（presentation/domain/data/core） | 可测试性、依赖反转、Web 扩展预留 | 三层架构（UI/Logic/Data）— 不如 CA 清晰 |
| AD002 | 2026-05-10 | Riverpod 2.x 状态管理 | 编译期安全、无 BuildContext 依赖、Provider 懒加载 | Bloc — 模板代码多；Provider — 运行时脆弱 |
| AD003 | 2026-05-10 | go_router ShellRoute 导航 | 声明式路由、嵌套导航原生支持 | Navigator 2.0 直接使用 — 复杂 |
| AD004 | 2026-05-10 | sqflite_common_ffi 替代 sqflite | Windows 桌面原生 SQLite，无 Flutter 引擎插件依赖 | sqflite — 仅移动端；drift — 太重 |
| AD005 | 2026-05-10 | OLED 暗色主题（#0A0A0A 背景 + #00B4D8 青蓝霓虹 + #FFB800 琥珀） | 不同于设计文档的海军蓝方案，改为更现代、降低眼疲劳的暗色系 | 海军蓝浅色 — 设计文档原案，但桌面端更适合暗色 |
| AD006 | 2026-05-10 | JetBrains Mono + IBM Plex Sans 字体 | 等宽数据显示 + 无衬线正文的最优组合，google_fonts 运行时加载 | Fira Code + Fira Sans — 设计文档原案，但 JetBrains Mono 中文兼容更好 |
| AD007 | 2026-05-10 | 实体使用不可变类 + copyWith 模式 | Clean Architecture 最佳实践，状态可追踪 | Mutable 可变类 — 易产生副作用 |
| AD008 | 2026-05-10 | toJson/fromJson 手动编写 | 避免 build_runner 依赖复杂化 Phase 1 | freezed + json_serializable — 代码生成更安全但增加依赖 |
| AD009 | 2026-05-10 | 枚举用 Dart enum 而非 int 常量 | 编译期类型安全，switch 穷举检查 | int 常量 — 无类型保障 |
| AD010 | 2026-05-10 | personnel_ids 用逗号分隔字符串存储（而非中间表 JOIN） | 简化 Schedule 模型的序列化，直接查询 String split | 纯多对多中间表 — 查询更灵活但序列化复杂 |
| AD011 | 2026-05-10 | DatabaseHelper 为单例模式 | 全局唯一 SQLite 连接，避免多连接竞态 | 多实例 — 可能引发锁冲突 |
| AD012 | 2026-05-10 | 工作树隔离开发（.worktrees/phase1-foundation） | 不影响主分支，Phase 完成后再合并 | 直接在 main 分支开发 — 无隔离保障 |
| AD013 | 2026-05-10 | Phase 3 三子阶段可并行（3 Agent） | 3a/3b/3c 完全独立，互不阻塞，可并行加速 | 顺序执行 — 更简单但慢 |