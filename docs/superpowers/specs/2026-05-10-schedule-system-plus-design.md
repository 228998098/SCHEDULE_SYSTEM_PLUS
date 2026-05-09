# schedule_system_plus 完整构建设计文档

**项目名称**: 智能排班系统 (schedule_system_plus)  
**设计日期**: 2026-05-10  
**设计版本**: v1.0  
**架构方案**: Clean Architecture + 桌面端优先 + Web 可扩展

---

## 1. 项目概述

### 1.1 项目背景

旧项目 `schedule_system`（位于 `E:\schedule_system`）为 Flutter Windows 桌面排班管理应用，已完成架构搭建、部分 UI 和"今日值班概览"模块，但排班核心引擎、SQLite 持久化、统计分析等功能未实现，现废弃。

`schedule_system_plus` 作为新项目重新完整构建：**重新初始化工程和架构，旧项目只参考需求、UI风格、今日值班组件和测试经验。**

### 1.2 核心目标

- **自动化排班**：五层递进算法（贪心→回溯→极限兜底）自动生成排班计划，确保所有哨位填满
- **公平性保障**：昼夜分离的公平积分系统，含午休(1.5x)、夜班(2.5x)、节假日(2.0x)权重
- **灵活配置**：多种班次配置模式（均分/手动/自定义）、人员时段限制、轮换池机制
- **易用性**：直观的 UI 设计，批量操作，Excel 导入导出，动效设计系统

### 1.3 用户场景

- **场景 1**：管理员早上打开系统，查看今日值班安排
- **场景 2**：管理员一键生成未来 7 天排班
- **场景 3**：人员请假后，重新排班调整缺口
- **场景 4**：月底统计分析公平性和工作量分布
- **场景 5**：新兵入队 / 人员离队，系统自动调整

### 1.4 核心价值

- **零缺席**：所有哨位全部时段有人员到位
- **长期公平**：30 天滚动窗口公平积分，昼夜分离，减少人为偏差
- **操作高效**：一键排班、批量操作、Excel 导入导出
- **可维护**：Clean Architecture 分层，TDD，全测试覆盖

---

## 2. 范围边界

### 2.1 本次包含

| 模块 | 内容 |
|------|------|
| 项目基座 | Flutter 工程初始化、Clean Architecture 目录、主题系统、路由、导航、测试框架 |
| 核心数据 | 人员、哨位、排班规则 SQLite 持久化，Repository 接口双实现预留 |
| 排班引擎 | 五层递进算法、候选人筛选、公平积分、冲突回溯、极限兜底 |
| 7 个页面 | 仪表盘、今日值班、排班管理、人员管理、哨位管理、统计分析、系统设置 |
| 导入导出 | Excel 人员导入导出、统计报表导出 |
| UI 动效 | 骨架屏、页面过渡、指标增量、交错入场、悬停微交互、弹窗动效 |
| 测试 | 分层测试金字塔：Domain → Provider → Widget → Page → E2E |

### 2.2 本次不包含

- 多用户登录鉴权
- HTTP / WebSocket 网络通信
- SQLCipher 加密（暂用标准 SQLite）
- PDF 导出与打印
- 移动端适配（iOS / Android）
- i18n 国际化
- CI/CD 流水线

### 2.3 验收标准

1. `flutter analyze` 零 issue
2. `flutter test` 全部通过
3. `flutter build windows --release` 构建成功
4. 7 个页面均正常渲染且可交互
5. 排班引擎 6 个专项测试全部通过
6. 人员 Excel 导入（20 人 < 3 秒）
7. 骨架屏加载态 → 数据态平滑过渡
8. 左侧导航栏可折叠，路由切换 < 200ms

---

## 3. 架构设计

### 3.1 整体结构

```
lib/
├── main.dart
├── presentation/              # UI 层
│   ├── pages/                # 7 个页面
│   ├── widgets/              # 可复用组件
│   └── providers/            # Riverpod 状态管理
│
├── domain/                    # 业务逻辑层（核心）
│   ├── entities/             # 领域实体（纯 Dart 对象）
│   ├── repositories/         # Repository 接口（抽象）
│   └── services/             # 业务服务（排班引擎、公平计算）
│
├── data/                      # 数据层
│   ├── models/               # 数据模型（DTO，对应 entities）
│   ├── repositories/         # Repository 实现（SQLite）
│   ├── datasources/          # 数据源（SQLite helper / import/export）
│   └── migrations/           # 数据库迁移
│
└── core/                      # 共享层
    ├── theme/                # 主题系统（颜色、字型、动效）
    ├── router/               # 路由配置（go_router）
    ├── constants/            # 常量定义
    ├── utils/                # 工具类
    └── errors/               # 错误类型
```

### 3.2 依赖规则

```
presentation → domain ← data
     ↓           ↓        ↓
          core (共享层)
```

- **presentation** 依赖 **domain**（通过 Repository 接口）
- **data** 依赖 **domain**（实现 Repository 接口）
- **domain** 不依赖任何外层（纯业务逻辑）
- 所有层都可以依赖 **core**

### 3.3 Web 扩展预留

```
现状：      Provider → Repository 接口 → SQLite 实现
扩展后：    Provider → Repository 接口 → HTTP 实现（新增）
```

Repository 接口在 domain 层定义，data 层只需增加一个 HTTP 实现，不碰 UI 和业务逻辑。

### 3.4 数据流

```
UI (Widget)
  ↓ 调用
Provider (Riverpod)
  ↓ 调用
Repository Interface (domain)
  ↓ 实现
Repository Impl (data)
  ↓ 调用
DataSource (SQLite)
  ↓ 返回
Model (DTO) → 映射 → Entity (domain) → 返回 → Provider → UI
```

---

## 4. 技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| Flutter | 3.x | Windows 桌面框架 |
| Dart | 3.x | 语言 |
| Riverpod | 2.x | 状态管理 + 代码生成 |
| go_router | latest | 声明式路由 |
| sqflite_common_ffi | latest | 本地 SQLite（Windows 系统库） |
| excel | latest | Excel 导入导出 |
| fl_chart | latest | 统计图表 |
| shimmer | latest | 骨架屏加载 |
| build_runner | latest | 代码生成 |

### 旧项目 pubspec 参考

旧项目 `pubspec.yaml` 位于 [E:\schedule_system\pubspec.yaml](file:///E:/schedule_system/pubspec.yaml)，依赖列表可直接参考，调整约束版本后迁移到新项目。

---

## 5. 核心领域模型

### 5.1 实体关系

```
Personnel（人员）── 包含不可值班时段、固定排班、昼夜积分
    │
    ├── 被分配到 → Schedule（排班记录）
    │                  │
    │                  └── 属于 → Post（哨位）
    │
    ├── 参与 → RotationPool（轮换池）
    │
    └── 提出 → SwapRequest（换哨请求）

SchedulingRules（排班规则）── 全局配置，约束所有排班
```

### 5.2 Personnel（人员实体）

| 字段 | 类型 | 说明 |
|------|------|------|
| id / name / rank / squad / platoon | 基础信息 | 人员基本标识 |
| status | 枚举 | active / vacation / leave / out / training |
| isNewRecruit / recruitGraceDays | 新兵标记 | 新兵免排班宽限期 |
| dutyRoleIds | List\<int\> | 可承担的职责 |
| unavailableTimes | List\<UnavailableTime\> | 不可值班 / 仅可值班时段 |
| fixedShiftPeriods | List\<FixedShiftPeriod\> | 固定排班时段（硬约束） |
| fairnessScoreDay / fairnessScoreNight | double | 昼夜分离公平积分 |
| totalShiftsCount | int | 累计值班次数 |

### 5.3 Post（哨位实体）

| 字段 | 类型 | 说明 |
|------|------|------|
| id / name | 基础 | 哨位标识 |
| requiredPersonnel | int | 每个班次需要人数 |
| matchMode | 枚举 | rank（军衔匹配）/ dutyRole（职责匹配） |
| rankRequirements / positions | List | 军衔要求 / 分工位列表 |
| scoreWeight | double | 积分权重（默认 1.0） |
| shiftConfigMode | 枚举 | evenDistribution / manual / custom |
| shiftsPerDay / shiftDurationMinutes | 配置 | 每日班次数 / 每班时长 |
| dayStartTime / customShiftSlots | 配置 | 起始时间 / 自定义时段列表 |

### 5.4 Schedule（排班记录）

| 字段 | 类型 | 说明 |
|------|------|------|
| id / date / startTime / endTime | 基础 | 排班时间 |
| postId | int | 关联哨位 |
| personnelIds | List\<int\> | 值班人员列表 |
| status | 枚举 | scheduled / modified / cancelled |
| isDayShift | bool | 白天/夜间标记 |
| scoreValue | double | 本次积分 |
| modificationNote / modifiedBy | 可选 | 修改日志 |

### 5.5 SchedulingRules（排班规则·全局配置）

| 参数 | 默认值 | 作用 |
|------|--------|------|
| minRestHours | 8 | 最小休息间隔（小时） |
| avoidConsecutiveShifts | true | 避免连哨 |
| avoidOvernightToMorning | true | 避免夜班→早班连续 |
| avoidSameShiftNextDay | true | 避免连续同班 |
| separateDayNightScores | true | 昼夜积分分离 |
| fairnessWindowDays | 7 | 公平性窗口（天） |
| lunchBreakWeight | 1.5 | 午休班积分系数 |
| nightShiftWeight | 2.5 | 夜班积分系数 |

### 5.6 UnavailableTime（不可值班时段）

- **mode = unavailable**：「这段时间不能值班」（外出、看病、开会）
- **mode = availableOnly**：「只有这段时间可以值班」（临时可用、倒休）
- 支持：单次 / 周期重复（每周固定日）/ 模板预览

### 5.7 关键枚举

```dart
enum PersonnelStatus { active, vacation, leave, out, training }
enum PostMatchMode { rank, dutyRole }
enum ShiftConfigMode { evenDistribution, manual, custom }
enum AvailabilityMode { unavailable, availableOnly }
enum SwapRequestStatus { pending, approved, rejected }
enum ShiftStatus { scheduled, ongoing, completed }
```

---

## 6. SQLite 表结构

### 6.1 核心表

```sql
-- 人员表
CREATE TABLE personnel (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL, rank TEXT NOT NULL, squad TEXT NOT NULL, platoon TEXT NOT NULL,
  status TEXT NOT NULL, custom_status_label TEXT,
  is_new_recruit INTEGER NOT NULL DEFAULT 0,
  recruit_grace_days INTEGER, recruit_join_date TEXT,
  fairness_score_day REAL NOT NULL DEFAULT 0.0,
  fairness_score_night REAL NOT NULL DEFAULT 0.0,
  total_shifts_count INTEGER NOT NULL DEFAULT 0,
  effective_days_in_service INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL, updated_at TEXT
);

-- 哨位表
CREATE TABLE posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL, required_personnel INTEGER NOT NULL,
  match_mode TEXT NOT NULL, rank_requirements TEXT,
  require_different_ranks INTEGER NOT NULL DEFAULT 0,
  score_weight REAL NOT NULL DEFAULT 1.0,
  is_required INTEGER NOT NULL DEFAULT 1,
  shift_config_mode TEXT NOT NULL,
  shifts_per_day INTEGER, shift_duration_minutes INTEGER,
  day_start_time TEXT, created_at TEXT NOT NULL, updated_at TEXT
);

-- 排班记录
CREATE TABLE schedules (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT NOT NULL, start_time TEXT NOT NULL, end_time TEXT NOT NULL,
  post_id INTEGER NOT NULL, status TEXT NOT NULL,
  modification_note TEXT, modified_by INTEGER, modified_at TEXT,
  score_value REAL NOT NULL, is_day_shift INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
);

-- 排班-人员多对多关联
CREATE TABLE schedule_personnel (
  schedule_id INTEGER NOT NULL, personnel_id INTEGER NOT NULL,
  PRIMARY KEY (schedule_id, personnel_id),
  FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE,
  FOREIGN KEY (personnel_id) REFERENCES personnel(id) ON DELETE CASCADE
);

-- 不可值班时段
CREATE TABLE unavailable_times (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  personnel_id INTEGER NOT NULL, mode TEXT NOT NULL DEFAULT 'unavailable',
  start_datetime TEXT NOT NULL, end_datetime TEXT NOT NULL,
  reason TEXT NOT NULL, is_recurring INTEGER NOT NULL DEFAULT 0,
  recurring_type TEXT, weekdays TEXT, recurring_end_date TEXT,
  template TEXT, template_params TEXT, created_at TEXT NOT NULL,
  FOREIGN KEY (personnel_id) REFERENCES personnel(id) ON DELETE CASCADE
);

-- 排班规则（单行配置）
CREATE TABLE scheduling_rules (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  min_rest_hours INTEGER NOT NULL DEFAULT 8,
  avoid_consecutive_shifts INTEGER NOT NULL DEFAULT 1,
  avoid_overnight_to_morning INTEGER NOT NULL DEFAULT 1,
  avoid_same_shift_next_day INTEGER NOT NULL DEFAULT 1,
  fairness_weight REAL NOT NULL DEFAULT 1.0,
  fairness_window_days INTEGER NOT NULL DEFAULT 7,
  separate_day_night_scores INTEGER NOT NULL DEFAULT 1,
  lunch_break_weight REAL NOT NULL DEFAULT 1.5,
  night_shift_weight REAL NOT NULL DEFAULT 2.5,
  updated_at TEXT NOT NULL
);
```

---

## 7. 页面结构与路由

### 7.1 页面总览

| 路由 | 页面 | 核心功能 |
|------|------|---------|
| /dashboard | 仪表盘 | 4 指标卡片 + 今日值班横幅入口 + 周排班图表 + 快捷操作 + 最近活动 |
| /today-duty | 今日值班 | 日期切换 + 统计摘要 + 时间轴/人员双视图 + 换哨操作 |
| /scheduling | 排班管理 | 日/周/月日历 + 一键智能排班 + 拖拽调整 + 冲突高亮 |
| /personnel | 人员管理 | 搜索筛选 + 列表 + CRUD + Excel 导入 |
| /posts | 哨位管理 | 哨位列表 + 配置弹窗 + 分工位编辑 |
| /statistics | 统计分析 | 公平分布图 + 工作量热力图 + 导出报表 |
| /settings | 系统设置 | 排班规则 + 数据库路径 + 备份恢复 |

### 7.2 路由配置

```
GoRouter → ShellRoute(MainLayout)
├─ /dashboard      → DashboardPage
├─ /today-duty     → TodayDutyPage
├─ /scheduling     → SchedulingPage
├─ /personnel      → PersonnelPage
├─ /posts          → PostsPage
├─ /statistics     → StatisticsPage
└─ /settings       → SettingsPage

MainLayout = Scaffold( Row( AppNavigationBar + child ) )
AppNavigationBar = 可折叠侧栏，高亮当前路由
```

### 7.3 页面间导航流

- 仪表盘 →（点击横幅）→ 今日值班
- 今日值班 →（换哨操作）→ 排班管理
- 排班管理 →（点击哨位）→ 哨位管理
- 哨位管理 →（点击人员）→ 人员管理
- 所有页面均可通过左侧导航栏直接跳转

---

## 8. UI 设计系统

### 8.1 配色方案：专业海军蓝

| 角色 | 色值 | 用途 |
|------|------|------|
| Primary | `#1E40AF` | 主色调 |
| Secondary | `#3B82F6` | 辅助色 |
| Accent / CTA | `#F59E0B` | 强调按钮/高亮 |
| Background | `#F8FAFC` | 页面背景 |
| Text Primary | `#1E3A8A` | 正文文字 |
| Text Secondary | `#475569` | 辅助文字 |
| Surface | `#FFFFFF` | 卡片表面 |
| Border | `#E2E8F0` | 边框 |
| Success | `#22C55E` | 正向指标 |
| Warning | `#F59E0B` | 警告 |
| Error | `#DC2626` | 错误 |

### 8.2 字体：Fira Code + Fira Sans

- 等宽数据：Fira Code（数值指标、统计数据）
- 无衬线正文：Fira Sans（标题、正文、UI 文本）

### 8.3 动效分层矩阵

**单页最多 1-2 个关键动效。**

| 层级 | 动效类型 | Flutter 实现 | 时长 |
|------|---------|-------------|------|
| L1 全局 | 页面过渡 | FadeTransition | 200ms |
| L1 全局 | 骨架屏加载态 | shimmer / AnimatedContainer 脉冲 | 持续 |
| L2 仪表盘 | 指标数字增量 | TweenAnimationBuilder\<int\> | 600ms easeOutCubic |
| L2 列表 | 交错入场 | ListView + SlideTransition stagger | 300ms × N |
| L2 统计 | 图表入场 | AnimatedContainer 宽度展开 | 400ms |
| L3 交互 | 悬停微交互 | MouseRegion + AnimatedScale(1.02) | 150ms |
| L3 按钮 | 操作加载态 | icon ↔ SizedBox(spinner) 切换 | 200ms |
| L3 弹窗 | Sheet/Dialog 入场 | SlideTransition | 250ms |

**动效红线（禁止）：**

1. ❌ 禁止 linear 线性缓动函数（必须用 easeOut / easeInOut）
2. ❌ 禁止超过 500ms 的 UI 过渡动画
3. ❌ 禁止装饰性无限循环动画（只用于加载指示器）
4. ❌ 禁止整页同时弹跳超过 2 个元素
5. ❌ 禁止 width/height 属性动画（用 transform + opacity）
6. ❌ 必须 dispose AnimationController

---

## 9. 排班引擎核心算法

### 9.1 五层递进策略

```
L1: 数据准备与预处理
    → 获取可用人员、初始化公平积分、加载哨位/轮换池配置、生成排班时段列表

L2: 固定分配（硬约束优先）
    → 固定时段人员直接到位、轮换池已启用则优先抽取

L3: 智能填充（公平性优先）
    → 按难度排序班次（夜班/午休优先）、逐个获取候选人、优先级排序、分配并验证约束

L4: 冲突解决（回溯）
    → 替换冲突人员、回溯调整前面的分配、尝试交换

L5: 极限模式（放宽约束）
    → 放宽「避免连哨」→ 放宽「不连续同班」→ 记录警告信息 → 每人每天最多 3-4 班
```

### 9.2 硬约束（必须满足）

1. **哨位填满**：所有哨位所有时段必须有人员到位（极端情况每人 3-4 班/天）
2. **固定时段约束**：固定排班时段人员必须准时到位
3. **轮换池约束**：已启用的轮换池必须按配置抽取
4. **不可值班时段**：unavailable 时段排除 / availableOnly 时段限定
5. **新兵宽限期**：新兵 recruitGraceDays 内不排班
6. **技能匹配**：军衔 rank / 职责 dutyRole 必须匹配哨位要求

### 9.3 软约束（尽量满足，可逐级放宽）

1. 避免连哨（avoidConsecutiveShifts）
2. 避免夜班→早班连续（avoidOvernightToMorning）
3. 避免连续同班（avoidSameShiftNextDay）
4. 最小休息间隔 ≥ 8h（minRestHours）
5. 公平性平衡（昼夜分离积分，7 天/30 天窗口）

### 9.4 候选人筛选逻辑

```
getCandidatesForShift():
  对每个可用人员：
    1. ❌ 不可值班时段冲突 → 排除
    2. ❌ 已被该班次分配 → 排除
    3. ❌ 新兵宽限期内 → 排除
    4. ❌ 技能不匹配 → 排除
    5. ❌ 连哨冲突 → 排除
    6. ❌ 连续同班 → 排除
    7. ❌ 夜班→早班 → 排除
    8. ✅ 计算优先级分数：
       score = 公平积分（低优先）+ 轮换池加成（若启用）- 疲劳度惩罚
  按优先级排序 → 逐个尝试分配 → 成功则更新积分、标记占用
```

### 9.5 公平性计算（昼夜分离）

- **白天公平积分**：30 天窗口内 ∑ scoreValue × weight（普通 1.0 · 午休 1.5 · 节假日 2.0）
- **夜间公平积分**：30 天窗口内 ∑ scoreValue × weight（夜班 2.5 · 凌晨 0-6 额外 ×1.3）
- 排班时选择积分最低的人，排完后累加当前班次积分

### 9.6 SchedulingService 接口

```dart
abstract class SchedulingService {
  Future<SchedulingResult> generateSchedule({
    required DateTime date,
    required List<int> postIds,
    SchedulingRules? overrides,
  });

  Future<List<int>> getCandidatesForShift({
    required int postId,
    required DateTime startTime,
    required DateTime endTime,
    required DateTime date,
  });

  Future<SchedulingValidation> validateSchedule({
    required DateTime date,
    required List<int> scheduleIds,
  });

  Future<Map<int, double>> getFairnessScores({
    required bool isDayShift,
  });
}
```

### 9.7 SchedulingResult

```dart
class SchedulingResult {
  final List<Schedule> schedules;
  final SchedulingLevel levelUsed;  // greedy | backtracking | extreme
  final List<String> warnings;
  final Map<int, double> dayScoresAfter;
  final Map<int, double> nightScoresAfter;
  final DateTime generatedAt;
  final Duration elapsedTime;
}
```

---

## 10. 测试策略

### 10.1 分层测试金字塔

| 层级 | 测试文件 | 覆盖范围 | 关键验收点 |
|------|---------|---------|-----------|
| Domain 单元 | 6 个 | 实体不变性、排班服务、公平计算、规则 | 极限缺人仍填满、积分无误、回溯不无限循环 |
| Provider 集成 | 8 个 | 加载/数据/错误态、筛选、刷新 | ProviderContainer override 可控、异步错误传递 |
| Widget | 12 个 | 渲染、交互、骨架屏、动效、空状态 | 骨架屏出现即消失、交错入场顺序正确、悬停响应 |
| Page | 3 个 | 完整页面挂载、核心交互路径 | 路由切换不崩溃、关键元素存在 |
| E2E | 1 个 | App 启动、导航可用 | flutter test 全绿 |

### 10.2 排班引擎专项测试 6 场景

1. **正常场景**：20 人 · 3 哨位 · 全部在岗 → 贪心一次完成 · 0 警告
2. **边界场景**：10 人在岗 · 不可值班时段重叠 → 回溯完成 · ≤5 警告
3. **极限场景**：5 人在岗 · 3 哨位全天 → 极限模式触发 · 每人≤4 班 · 哨位填满
4. **公平性验证**：连续 7 天排班 → 始末积分差 ≤ 20%
5. **新兵宽限**：新兵 3 天窗口内不排 · 过期恢复
6. **积分权重**：午休 1.5× · 夜班 2.5× · 节假日 2.0× → 乘积正确、无精度丢失

### 10.3 CI 门禁

```bash
flutter analyze          # 静态分析（0 issue）
flutter test             # 全部测试通过
flutter build windows --release  # Windows 构建成功
```

三项全绿 = 一个阶段完成。

---

## 11. 文件结构：Create / Modify

### 11.1 Create（新建文件）

以下为 `schedule_system_plus` 需要创建的全部源文件，**旧项目代码不直接复制**，选择性吸收旧项目逻辑后重写：

```
lib/
├── main.dart                                          # App 入口
├── core/
│   ├── theme/
│   │   ├── app_colors.dart                            # 海军蓝配色体系
│   │   ├── app_text_styles.dart                       # Fira Code/Sans 字型
│   │   ├── app_theme.dart                             # Material 3 主题
│   │   └── app_animations.dart                        # 动效常量（时长/曲线）
│   ├── router/
│   │   └── app_router.dart                            # go_router + ShellRoute
│   ├── constants/
│   │   └── app_constants.dart                         # 间距/圆角/通用常量
│   ├── utils/
│   │   ├── date_utils.dart                            # 日期工具
│   │   └── json_utils.dart                            # JSON 序列化辅助
│   └── errors/
│       └── app_exceptions.dart                        # 自定义异常
├── domain/
│   ├── entities/
│   │   ├── personnel.dart                             # 人员实体
│   │   ├── post.dart                                  # 哨位实体
│   │   ├── schedule.dart                              # 排班实体
│   │   ├── scheduling_rules.dart                      # 排班规则
│   │   ├── unavailable_time.dart                      # 不可值班时段
│   │   ├── swap_request.dart                          # 换哨请求
│   │   ├── rotation_pool.dart                         # 轮换池
│   │   └── today_duty.dart                            # 今日值班聚合实体
│   ├── repositories/
│   │   ├── personnel_repository.dart                  # 人员接口
│   │   ├── post_repository.dart                       # 哨位接口
│   │   ├── schedule_repository.dart                   # 排班接口
│   │   ├── rules_repository.dart                      # 规则接口
│   │   ├── today_duty_repository.dart                 # 今日值班接口
│   │   ├── statistics_repository.dart                 # 统计接口
│   │   ├── import_export_repository.dart              # 导入导出接口
│   │   └── backup_repository.dart                     # 备份恢复接口
│   └── services/
│       ├── scheduling_service.dart                    # 排班引擎抽象
│       ├── scheduling_service_impl.dart               # 排班引擎实现
│       └── fairness_calculator.dart                   # 公平积分计算器
├── data/
│   ├── models/
│   │   ├── personnel_model.dart                       # 人员 DTO
│   │   ├── post_model.dart                            # 哨位 DTO
│   │   ├── schedule_model.dart                        # 排班 DTO
│   │   └── rules_model.dart                           # 规则 DTO
│   ├── repositories/
│   │   ├── personnel_repository_impl.dart
│   │   ├── post_repository_impl.dart
│   │   ├── schedule_repository_impl.dart
│   │   ├── rules_repository_impl.dart
│   │   ├── today_duty_repository_impl.dart
│   │   ├── statistics_repository_impl.dart
│   │   ├── import_export_repository_impl.dart
│   │   └── backup_repository_impl.dart
│   ├── datasources/
│   │   ├── database_helper.dart                       # SQLite 初始化
│   │   └── excel_handler.dart                         # Excel 读写
│   └── migrations/
│       └── v1_initial_schema.dart                     # 初始表结构
└── presentation/
    ├── pages/
    │   ├── dashboard_page.dart
    │   ├── today_duty_page.dart
    │   ├── scheduling_page.dart
    │   ├── personnel_page.dart
    │   ├── posts_page.dart
    │   ├── statistics_page.dart
    │   └── settings_page.dart
    ├── widgets/
    │   ├── app_navigation_bar.dart                     # 侧栏导航
    │   ├── metric_card.dart                            # 指标卡片
    │   ├── today_duty_banner.dart                      # 值班横幅入口
    │   ├── shift_card.dart                             # 班次卡片
    │   ├── today_duty_timeline_view.dart               # 时间轴视图
    │   ├── today_duty_personnel_view.dart              # 人员分组视图
    │   ├── schedule_calendar.dart                      # 排班日历
    │   ├── personnel_form.dart                         # 人员表单
    │   ├── post_form.dart                              # 哨位表单
    │   ├── skeleton_loader.dart                        # 骨架屏通用组件
    │   └── animated_counter.dart                       # 数字增量动效
    └── providers/
        ├── dashboard_provider.dart
        ├── today_duty_provider.dart
        ├── scheduling_provider.dart
        ├── personnel_provider.dart
        ├── posts_provider.dart
        ├── statistics_provider.dart
        ├── settings_provider.dart
        └── init_providers.dart                         # 全局初始化 Provider
```

### 11.2 Modify（修改文件）

- `pubspec.yaml` — 新项目从零创建，无修改文件

### 11.3 测试文件

```
test/
├── domain/
│   ├── entities/
│   │   ├── personnel_test.dart
│   │   ├── post_test.dart
│   │   └── schedule_test.dart
│   └── services/
│       ├── scheduling_service_test.dart               # 6 个排班专项
│       └── fairness_calculator_test.dart
├── presentation/
│   ├── providers/
│   │   ├── dashboard_provider_test.dart
│   │   ├── today_duty_provider_test.dart
│   │   ├── personnel_provider_test.dart
│   │   └── scheduling_provider_test.dart
│   ├── widgets/
│   │   ├── metric_card_test.dart
│   │   ├── today_duty_banner_test.dart
│   │   ├── shift_card_test.dart
│   │   ├── today_duty_timeline_view_test.dart
│   │   └── today_duty_personnel_view_test.dart
│   └── pages/
│       ├── dashboard_page_test.dart
│       ├── today_duty_page_test.dart
│       └── scheduling_page_test.dart
└── widget_test.dart
```

---

## 12. 实现阶段划分建议

| 阶段 | 内容 | 产出 |
|------|------|------|
| **1. 项目基座** | Flutter init、pubspec、Clean Architecture 目录、主题、路由、导航 | 可启动的空白 App，7 个路由可切换 |
| **2. 核心数据** | 6 个 Domain 实体 + 6 张 SQLite 表 + Repository 接口 + SQLite 实现 | 数据层完整，Provider 可读写数据 |
| **3. UI 页面** | 7 个页面 Widget 实现（Mock 数据先跑通） | 所有页面可见，交互可用 |
| **4. 排班引擎** | SchedulingService 完整实现 + 公平计算器 + 6 个专项测试 | 排班核心可用 |
| **5. 导入导出** | Excel 人员导入 + 统计导出 | 数据互通 |
| **6. 集成完善** | 页面接入真实数据源、动效、骨架屏、边界处理、全测试通过 | `flutter analyze` / `flutter test` / `flutter build` 全绿 |

---

## 13. 旧项目吸收清单

| 旧项目资源 | 吸收方式 |
|-----------|---------|
| `pubspec.yaml` 依赖列表 | 直接参考，调整版本后迁移 |
| `core/theme/` 主题系统 | 重写为新配色（海军蓝），架构可参考 |
| `core/router/app_router.dart` | 参考 ShellRoute 模式，重写路由表 |
| `domain/entities/today_duty.dart` | 逻辑可参考，加入完整实体体系 |
| `presentation/widgets/` 今日值班组件 | 参考 UI 结构，改用新配色 + 动效 |
| `presentation/pages/dashboard_page.dart` | 参考布局结构 |
| `presentation/pages/personnel_page.dart` | 参考搜索筛选模式 |
| `test/` 测试用例 | 参考测试组织方式 |
| `docs/superpowers/specs/` 设计文档 | 参考领域模型和算法设计 |
