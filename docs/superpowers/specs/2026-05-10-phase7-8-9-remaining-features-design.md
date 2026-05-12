# Phase 7-8-9：剩余功能补齐设计文档

**项目名称**: schedule_system_plus
**功能模块**: 导入导出 / 体验补齐 / 交付收尾
**设计日期**: 2026-05-10
**设计版本**: v1.0
**架构方案**: Clean Architecture（沿用现有 DDD 分层）

---

## 1. 功能概述

### 1.1 项目背景

排班引擎四阶段算法升级（Phase 1-4）已全部完成，64 个测试通过。对照原实现计划 `2026-05-10-schedule-system-plus-implementation.md`，Phase 5（导入导出）和 Phase 6（集成完善）尚未实施。此外，盘点发现三个用户体验缺口。

### 1.2 用户场景

| 场景 | 当前状态 | 目标 |
|------|---------|------|
| 连队文书批量导入新兵 | 不可用 | 选 Excel → 校验 → 一键写入 |
| 周报导出人员排班统计 | 不可用 | 点导出 → 生成 .xlsx |
| 系统故障后恢复数据 | 可用但不完整 | 备份/恢复按钮可用 |
| 管理员使用轮换池 | 页面存在但找不到入口 | 侧栏导航可见 |
| 哨位多时快速定位 | 无法搜索 | 搜索框实时过滤 |
| 自定义状态约束 | 实体已建但无法持久化 | 可存储可查询 |

### 1.3 核心价值

- **数据进出闭环**：人员可批量导入，报表可导出，系统可备份恢复
- **体验完整**：入口齐全、搜索就位、空错态覆盖
- **交付可发布**：Release 构建通过、CHANGELOG 可追溯

---

## 2. 范围边界

### 2.1 本次包含

| 阶段 | 内容 |
|------|------|
| Phase 7 | Excel 人员导入（.xlsx 读取+校验） |
| Phase 7 | Excel 人员导出（生成 .xlsx） |
| Phase 7 | 统计报表 Excel 导出 |
| Phase 8a | 轮换池页面接入主导航 |
| Phase 8b | 哨位管理页搜索/筛选 |
| Phase 8c | CustomStatusTemplate Repository + 数据库迁移 V4 |
| Phase 9a | Dashboard 空状态补丁 |
| Phase 9a | Scheduling 整月无数据提示 |
| Phase 9b | `flutter build windows --release` 验证 |
| Phase 9c | CHANGELOG.md |

### 2.2 本次不包含

| 排除项 | 原因 |
|--------|------|
| 用户自定义 Excel 模板 | YAGNI — 列名固定即可 |
| predictConflicts 冲突预警 | 折中方案跳过，ConflictDetector 已覆盖核心能力 |
| CustomStatusTemplate Provider / UI 页面 | 当前排班引擎用枚举+unavailableTimes 已覆盖约束 |
| 动效统一重做 | 现有页面动效已基本可用 |
| 多语言/国际化 | 纯内网系统，中文硬编码即可 |

### 2.3 验收标准

| 阶段 | 验收项 |
|------|--------|
| Phase 7 | `flutter test` 新增 4+ 导入导出测试通过 |
| Phase 7 | 手动验证：导入 .xlsx → 人员列表可见；导出 .xlsx 可打开 |
| Phase 8 | 轮换池在侧栏可见可点击，哨位搜索框输入即过滤，CST 表创建成功 |
| Phase 9 | Dashboard 空态显示引导文案，Scheduling 空态显示提示 |
| Phase 9 | `flutter build windows --release` 成功 |
| Phase 9 | CHANGELOG.md 存在且覆盖全版本 |

---

## 3. 架构设计

### 3.1 整体结构

```
Phase 7: 修改 import_export_repository_impl.dart（数据层）
Phase 8: 修改 router/nav/posts_page + 新增 CST repo（表现层+数据层）
Phase 9: 修改 dashboard_page/scheduling_page + 构建验证（表现层+构建）
```

### 3.2 依赖规则

- Phase 7/8 完全独立，可并行
- Phase 9 依赖 Phase 7+8 完成后执行构建验证
- 不引入新依赖包（`excel` 已在 pubspec.yaml）

### 3.3 数据流

```
Excel 文件 → excel 包读取 → 按列名映射 → List<Personnel> + 校验错误
           → PersonnelRepository.create() 逐条写入 SQLite

PersonnelRepository.getAll() → List<Personnel> → excel 包生成 .xlsx

数据库文件 → VACUUM INTO → 备份 .db 文件
```

---

## 4. 领域模型 / 数据结构

### 4.1 Excel 导入模板列名（固定）

```
姓名 | 军衔 | 中队 | 排 | 状态 | 职责角色 | 新兵 | 缓训天数
name | rank | squad | platoon | status | dutyRoles | isNewRecruit | recruitGraceDays
```

### 4.2 CustomStatusTemplate 数据库表（V4 迁移）

```sql
CREATE TABLE IF NOT EXISTS custom_status_templates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  status_name TEXT NOT NULL,
  constraints_json TEXT DEFAULT '',
  enabled INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT
);
```

---

## 5. 交互和 UI 设计

### 5.1 轮换池导航入口

`app_navigation_bar.dart` `_navItems` 增加：

```dart
_NavItem(path: '/rotation-pool', label: '轮换池', icon: Icons.repeat_rounded),
```

位置：放在哨位管理之后、统计分析之前。

### 5.2 哨位搜索

`posts_page.dart` 顶部新增搜索栏 + 必设筛选下拉：

```
┌──────────────────────────────────────────────┐
│ [🔍 搜索哨位名称或定位...]  [必设 ▼]  [+ 新增] │
└──────────────────────────────────────────────┘
```

前端过滤，不新增 Repository 方法。

### 5.3 空状态补丁

**Dashboard**：当 `totalPersonnel == 0 && totalPosts == 0` 时，替换 4 个指标卡片为引导卡片：

> "暂无数据，请先在人员管理和哨位管理中录入信息"

**Scheduling**：当 `schedulesByDate` 所有日期都无排班时，日历下方显示：

> "暂无排班数据，请先选择日期并执行排班"

---

## 6. 测试策略

### 6.1 单元测试（Phase 7）

| 测试 | 内容 |
|------|------|
| `importPersonnel normal` | 读取含 3 人数据的 .xlsx，返回 3 个 Personnel |
| `importPersonnel invalid` | 缺必填字段的行返回校验错误，其他行正常 |
| `importPersonnel empty` | 空文件返回空列表 |
| `exportPersonnel roundtrip` | 导出后再导入，人员信息一致 |

### 6.2 手动验收路径

1. 导入测试 .xlsx → 人员管理页可见新数据
2. 人员管理页点导出 → 双击 .xlsx 可在 Excel 打开
3. 侧栏点轮换池 → 页面正常切换
4. 哨位管理搜索框输入 "哨位A" → 列表仅显示匹配项
5. Dashboard 无数据时显示引导文案
6. `flutter build windows --release` → 成功

---

## 7. 文件清单

### Phase 7：数据进出

| 操作 | 文件 | 说明 |
|------|------|------|
| **修改** | `lib/data/repositories/import_export_repository_impl.dart` | 实现 importPersonnel/exportPersonnel/exportStatistics |
| **新增** | `test/data/repositories/import_export_test.dart` | 4+ 测试 |

### Phase 8：体验补齐

| 操作 | 文件 | 说明 |
|------|------|------|
| **修改** | `lib/core/router/app_router.dart` | 新增 `/rotation-pool` 路由 |
| **修改** | `lib/presentation/widgets/app_navigation_bar.dart` | 侧栏增加轮换池项 |
| **修改** | `lib/presentation/pages/posts_page.dart` | 搜索框 + 必设筛选 |
| **新增** | `lib/domain/repositories/custom_status_template_repository.dart` | 抽象接口 |
| **新增** | `lib/data/repositories/custom_status_template_repository_impl.dart` | SQLite 实现 |
| **修改** | `lib/data/datasources/database_helper.dart` | V4 迁移 |
| **修改** | `lib/core/constants/app_constants.dart` | dbVersion 3→4 |

### Phase 9：交付收尾

| 操作 | 文件 | 说明 |
|------|------|------|
| **修改** | `lib/presentation/pages/dashboard_page.dart` | 空态引导卡片 |
| **修改** | `lib/presentation/pages/scheduling_page.dart` | 整月无排班提示 |
| **新增** | `CHANGELOG.md` | 版本历史 |

### 汇总

| 阶段 | 新增 | 修改 | 测试 |
|------|------|------|------|
| Phase 7 | 0 | 1 | 1 |
| Phase 8 | 2 | 5 | 0 |
| Phase 9 | 1 | 2 | 0 |
| **合计** | **3** | **8** | **1** |
