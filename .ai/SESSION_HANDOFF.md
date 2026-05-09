# SESSION HANDOFF

**日期**: 2026-05-10
**工作目录**: `E:\schedule_system_plus\.worktrees\phase1-foundation`

## 上次完成的工作

### 最近一次变更
- ✅ 创建 `.trae/rules/continuity-state-enforcement.md` — 状态更新硬性约束规则
- ✅ 更新 `.ai/CHECKLIST.md` — 加入"新 session 启动硬性步骤"+"回合结束前自检"
- ✅ 更新 `.ai/PROJECT_MEMORY.json` — 加入约束规则引用
- ✅ 更新 `PROJECT_STATUS.md` — new session instructions 加入硬性约束步骤
- ✅ 更新本文件 — 加入硬性约束引用

### Phase 1: 项目基座
- `flutter analyze` ✅ No issues
- `flutter test` ✅ 1 passed
- `flutter build windows --release` ✅ Built successfully

重写了 Phase 1 的整个 UI 层（之前其他模型生成的浅色主题不对）：

| 文件 | 内容 |
|------|------|
| `lib/core/theme/app_colors.dart` | OLED 暗色：背景 #0A0A0A，青蓝霓虹 primary #00B4D8，琥珀 accent #FFB800 |
| `lib/core/theme/app_text_styles.dart` | JetBrains Mono（标题/数据）+ IBM Plex Sans（正文），google_fonts 加载 |
| `lib/core/theme/app_theme.dart` | 完整 Material 3 暗色主题：ColorScheme.dark + TextTheme + 卡片/输入框/按钮/弹窗/SnackBar |
| `lib/core/theme/app_animations.dart` | 120/180/280/350/500ms，easeOutCubic |
| `lib/presentation/widgets/app_navigation_bar.dart` | 品牌区（盾牌+渐变底）+ 左侧 2px 青色指示条 + hover 效果 + ListView 导航 |
| `pubspec.yaml` | 加入 google_fonts: ^6.2.1 |
| `lib/main.dart` | 改用 AppTheme.darkTheme |

## 当前代码状态

- **Git**: `.worktrees/phase1-foundation` 是独立工作树，有未提交修改
- **目录结构**: Clean Architecture 四层完整（presentation/domain/data/core），domain 和 data 层仍为空
- **7 个页面**: 全部是占位标题（`Text('页面名')`），无实际业务
- **路由**: go_router + ShellRoute，7 路由正常
- **导航栏**: 可折叠，动效引用 AppAnimations 常量

## 下一步推荐任务

Phase 2 - 核心数据层（按实现计划第 2 节）：
1. 创建 `lib/core/errors/app_exceptions.dart` + `lib/core/utils/date_utils.dart`
2. 创建 6 个 domain entities
3. 编写实体单元测试
4. 创建 Repository 接口（domain 层）
5. 创建 data/models/
6. 创建 database_helper + migrations
7. 创建 SQLite Repository 实现
8. 创建全局初始化 Provider

## 已知风险

- JetBrains Mono / IBM Plex Sans 首次运行时需要网络下载（google_fonts 缓存到本地）
- 工作树路径非标准（`.worktrees/phase1-foundation`），cd 进去才能 flutter 操作
- 测试覆盖率极低（仅有 1 个 widget_test）

## 🔒 硬性约束（必读）

**.trae/rules/continuity-state-enforcement.md** 强制规定：
- 每次代码修改后必须更新 `PROJECT_MEMORY.json` + `SESSION_HANDOFF.md` + `TODO.md`
- 新会话必须先读所有 `.ai/` 文件，`flutter analyze` 验证状态，才能动手
- 任何窗口、任何 Agent、任何模型，一律此流程

## 千万别忘记

- 工作树路径：`cd E:\schedule_system_plus\.worktrees\phase1-foundation`
- 规格文档：`docs/superpowers/specs/2026-05-10-schedule-system-plus-design.md`
- 实现计划：`docs/superpowers/plans/2026-05-10-schedule-system-plus-implementation.md`
- 状态约束：`.trae/rules/continuity-state-enforcement.md`
- 旧项目参考：`E:\schedule_system`（pubspec 依赖、今日值班组件、设计文档）
- 验证门禁：`flutter analyze && flutter test && flutter build windows` 三项全绿

## 建议的新 session prompt

```
继续 schedule_system_plus 项目。读取 .ai/SESSION_HANDOFF.md，
先 cd 到 .worktrees/phase1-foundation，跑 flutter analyze 确认状态，
然后继续 Phase 2 核心数据层。
```

或者更简单：

```
继续 schedule_system_plus，先看 .ai/SESSION_HANDOFF.md
```

## 多 Agent 并行提示

Phase 3 时可以 3 Agent 并行：
- Agent 1: 仪表盘 + 今日值班 (Phase 3a)
- Agent 2: 人员管理 + 哨位管理 (Phase 3b)
- Agent 3: 排班管理 + 统计 + 设置 (Phase 3c)
