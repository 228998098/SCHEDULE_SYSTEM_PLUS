# schedule_system_plus

智能排班系统 — 基于 Flutter 的 Windows 桌面应用，为连队/哨位提供**五层递进排班算法**、**公平性分析**、**冲突检测**和 **Excel 数据导入导出**。

[![Tests](https://img.shields.io/badge/tests-71%2F71%20passed-brightgreen)](#)
[![Dart](https://img.shields.io/badge/dart-%3E%3D3.11.4-blue)](https://dart.dev)
[![Flutter](https://img.shields.io/badge/flutter-3.x-02569B)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-Windows%20Desktop-0078D6)](#)

## 目录

- [用途](#用途)
- [技术栈](#技术栈)
- [功能](#功能)
- [架构](#架构)
- [快速开始](#快速开始)
- [项目结构](#项目结构)
- [开发跟进](#开发跟进)
- [测试](#测试)
- [构建](#构建)

## 用途

本系统面向连队文书及管理人员，解决以下核心问题：

- **排班自动化**：根据人员状态、军衔、岗位职责、轮换池等多维约束，一键生成排班方案
- **冲突检测**：实时检测同哨位同时段、连哨、技能不匹配等硬约束冲突
- **公平性控制**：基于 30 天窗口的指数衰减公平积分，自动平衡各人员值班负担
- **数据进出闭环**：Excel 批量导入人员，一键导出排班统计报表
- **替补推荐**：值班突发事件时自动推荐最合适的替补人员

## 技术栈

| 层级 | 技术 | 说明 |
|------|------|------|
| **框架** | Flutter 3.x | Windows 桌面应用 |
| **语言** | Dart ≥3.11.4 | 类型安全、空安全 |
| **状态管理** | flutter_riverpod 2.6 | 响应式 Provider 架构 |
| **路由** | go_router 14.6 | ShellRoute 多页面导航 |
| **持久化** | sqflite (SQLite) | 本地数据库，4 次版本迁移 |
| **图表** | fl_chart 0.70 | 统计报表可视化 |
| **Excel** | excel 4.0 | .xlsx 读写 |
| **架构** | Clean Architecture | presentation / domain / data / core 四层 |

### 所有依赖

| 依赖 | 用途 |
|------|------|
| flutter_riverpod + riverpod_annotation | 响应式状态管理 |
| go_router | 声明式路由 + 嵌套导航 |
| sqflite_common_ffi + path_provider | SQLite 本地数据库 |
| uuid | 实体唯一标识 |
| intl | 日期格式化 |
| fl_chart | 统计图表 |
| excel | Excel 导入导出 |
| file_picker | 文件选择对话框 |
| google_fonts | 字体加载 (JetBrains Mono / IBM Plex Sans) |
| shimmer | 骨架屏加载动画 |

## 功能

### 排班引擎（核心）

- **五层递进算法**：数据准备 → 固定分配 → 智能填充 → 冲突回溯（DFS）→ 极限兜底
- **6 项硬约束**：人员状态 / 不可用时段 / 新兵保护 / 岗位技能 / 连哨限制 / 同班互斥
- **5 项软约束**：连哨惩罚 / 夜早连续惩罚 / 同班分散 / 最小休息间隔 / 公平平衡
- **周末加成**：周六 ×1.2 / 周日 ×1.5（可配置）
- **同时段哨位分组互斥**：同一时段相邻哨位不能由相同人员担任
- **缓存预加载**：ConflictDetector 惰性缓存 + 增量更新

### 公平性系统

- **指数衰减积分**：越近的值班权重越高
- **昼夜分离计算**：白班 / 晚班 / 凌晨分别计分
- **30 天滑动窗口**：有效天数平均，避免长期离队者积分扭曲
- **公平性警报**：阈值检查 + 按人员分项分数
- **替补推荐**：公平积分最低前 5 名自动推荐

### 人员管理

- 16 级军事军衔体系（列兵 → 一级军士长）
- 8 种人员状态（在岗 / 休假 / 请假 / 外出 / 轮休 / 训练 / 连值班员 / 自定义）
- 岗位职责匹配（dutyRole）
- 新兵保护 + 缓训天数
- 搜索 / 军衔筛选 / 状态筛选 / 复选框批量操作

### 哨位管理

- 哨位 CRUD（名称 / 岗位 / 必设标记 / 匹配模式 Rank / DutyRole）
- 实时搜索：匹配哨位名称 + 岗位名称
- 必设筛选下拉
- 自定义值班时段（FixedShiftPeriod 多时段添加 / 编辑 / 删除）

### 轮换池

- 人员分组管理（PoolTimeRange 时段范围）
- SQLite 持久化（V2 数据库迁移）
- 排班引擎注入轮换池约束

### 数据进出

- **Excel 导入**：按列名映射（姓名 / 军衔 / 中队 / 排 / 状态 / 职责 / 新兵 / 缓训天数），逐行校验
- **Excel 导出**：人员列表导出 + 统计报表键值对导出
- **备份恢复**：SQLite VACUUM INTO 热备份

### 仪表盘

- 4 个指标卡片（总人数 / 哨位数 / 今日值班 / 空缺）
- 空状态引导（无数据时显示录入提示）
- 快速操作入口

### 体验

- OLED Command Center 暗色主题（青蓝霓虹 + 琥珀强调色）
- 可折叠左侧导航栏（LED 指示条）
- 骨架屏加载态
- 空状态 / 错误态全覆盖

## 架构

```
┌─────────────────────────────────────────┐
│  presentation/                          │
│  pages/ providers/ widgets/             │  ← UI 层（Flutter Widget + Riverpod）
├─────────────────────────────────────────┤
│  domain/                                │
│  entities/ services/ repositories/      │  ← 领域层（纯 Dart，无依赖）
├─────────────────────────────────────────┤
│  data/                                  │
│  repositories/ models/ datasources/     │  ← 数据层（SQLite 实现）
│  services/ migrations/                  │
├─────────────────────────────────────────┤
│  core/                                  │
│  constants/ theme/ router/ utils/       │  ← 基础设施层
│  errors/                                │
└─────────────────────────────────────────┘
```

依赖方向：`presentation → domain ← data → core`（领域层不依赖任何外层）

## 快速开始

### 环境要求

- Flutter SDK ≥3.x（Dart ≥3.11.4）
- Windows 10/11
- Visual Studio 2022（含"使用 C++ 的桌面开发"工作负载）

### 运行

```bash
# 克隆项目
git clone <repo-url>
cd schedule_system_plus

# 安装依赖
flutter pub get

# 运行开发模式
flutter run -d windows

# 运行测试
flutter test

# 静态分析
flutter analyze

# Release 构建
flutter build windows --release
```

## 项目结构

```
schedule_system_plus/
├── lib/
│   ├── core/                              # 基础设施层
│   │   ├── constants/
│   │   │   ├── app_constants.dart         # 应用常量（间距/圆角/DB版本）
│   │   │   └── military_ranks.dart        # 16 级军衔常量
│   │   ├── errors/
│   │   │   └── app_exceptions.dart        # 自定义异常
│   │   ├── router/
│   │   │   └── app_router.dart            # go_router 路由配置
│   │   ├── theme/
│   │   │   ├── app_animations.dart        # 动效常量
│   │   │   ├── app_colors.dart            # 暗色主题色板
│   │   │   ├── app_text_styles.dart       # 文字样式系统
│   │   │   └── app_theme.dart             # Material 3 主题
│   │   └── utils/
│   │       └── date_utils.dart            # 日期工具函数
│   │
│   ├── domain/                            # 领域层（纯 Dart）
│   │   ├── entities/                      # 11 个领域实体
│   │   │   ├── personnel.dart             # 人员
│   │   │   ├── post.dart                  # 哨位
│   │   │   ├── schedule.dart              # 排班记录
│   │   │   ├── scheduling_rules.dart      # 排班规则
│   │   │   ├── rotation_pool.dart         # 轮换池
│   │   │   ├── custom_status_template.dart # 自定义状态模板
│   │   │   ├── conflict_result.dart       # 冲突检测结果
│   │   │   ├── swap_request.dart          # 换班申请
│   │   │   ├── unavailable_time.dart      # 不可用时段
│   │   │   └── enums.dart                 # 13 个枚举类型
│   │   ├── services/                      # 领域服务
│   │   │   ├── scheduling_service.dart    # 排班引擎抽象接口
│   │   │   ├── fairness_calculator.dart   # 公平积分计算器
│   │   │   └── conflict_detector.dart     # 冲突检测器抽象
│   │   └── repositories/                  # 10 个仓储接口
│   │
│   ├── data/                              # 数据层（SQLite 实现）
│   │   ├── datasources/
│   │   │   └── database_helper.dart       # SQLite 连接管理 + 4 次迁移
│   │   ├── migrations/
│   │   │   ├── v1_initial_schema.dart     # V1：初始表结构
│   │   │   └── v2_rotation_pool.dart      # V2：轮换池 + 规则扩展
│   │   ├── models/                        # 6 个数据模型（toJson/fromJson）
│   │   ├── repositories/                  # 10 个仓储实现
│   │   └── services/
│   │       ├── scheduling_service_impl.dart # 排班引擎完整实现
│   │       └── conflict_detector_impl.dart  # 冲突检测器实现
│   │
│   ├── presentation/                      # 表现层
│   │   ├── pages/                         # 8 个完整页面
│   │   │   ├── dashboard_page.dart        # 仪表盘
│   │   │   ├── personnel_page.dart        # 人员管理
│   │   │   ├── posts_page.dart            # 哨位管理
│   │   │   ├── scheduling_page.dart       # 排班管理
│   │   │   ├── rotation_pool_page.dart    # 轮换池
│   │   │   ├── today_duty_page.dart       # 今日值班
│   │   │   ├── statistics_page.dart       # 统计分析
│   │   │   └── settings_page.dart         # 系统设置
│   │   ├── providers/                     # 9 个 Riverpod Provider
│   │   │   └── init_providers.dart        # Provider 注册中心
│   │   └── widgets/                       # 13 个可复用组件
│   │       ├── app_navigation_bar.dart    # 左侧导航栏
│   │       ├── metric_card.dart           # 统计指标卡片
│   │       ├── schedule_calendar.dart     # 日历排班视图
│   │       ├── personnel_form.dart        # 人员表单（含状态联动）
│   │       ├── post_form.dart             # 哨位表单
│   │       ├── rotation_pool_form.dart    # 轮换池表单
│   │       ├── shift_card.dart            # 班次卡片
│   │       ├── skeleton_loader.dart       # 骨架屏
│   │       ├── animated_counter.dart      # 数字动画
│   │       ├── today_duty_banner.dart     # 值班横幅
│   │       ├── today_duty_personnel_view.dart  # 值班人员列表
│   │       └── today_duty_timeline_view.dart   # 值班时间线
│   │
│   └── main.dart                          # 应用入口
│
├── test/                                  # 测试（71 个用例）
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── personnel_test.dart
│   │   │   ├── post_test.dart
│   │   │   └── schedule_test.dart
│   │   └── services/
│   │       ├── scheduling_matching_test.dart    # 13 个匹配测试
│   │       ├── fairness_calculator_test.dart    # 12 个公平性测试
│   │       ├── multi_day_scheduling_test.dart   # 7 个多日排班测试
│   │       └── recommend_substitutes_test.dart  # 替补推荐测试
│   └── data/
│       └── repositories/
│           └── import_export_test.dart          # 7 个导入导出测试
│
├── windows/                               # Windows 平台配置
│   ├── runner/                            # 窗口管理 + 应用入口
│   └── flutter/                           # 插件注册
│
├── pubspec.yaml                           # 项目配置（16 个依赖）
├── analysis_options.yaml                  # Dart 静态分析规则
├── CHANGELOG.md                           # 版本历史
├── PROJECT_STATUS.md                      # 项目状态
└── TODO.md                                # 任务跟踪
```

## 数据库

| 版本 | 内容 |
|------|------|
| V1 | 初始表结构：personnel / posts / schedules / duties / today_duties / scheduling_rules |
| V2 | rotation_pools 表 + scheduling_rules 扩展 7 字段 |
| V3 | weekendBonusConfig：saturday_bonus_multiplier / sunday_bonus_multiplier |
| V4 | custom_status_templates 表（id / name / status_name / constraints_json / enabled） |

## 开发跟进

### 版本历史

| 版本 | 日期 | 内容 |
|------|------|------|
| v1.0.0 | 2026-05-09 | Phase 1-4：项目基座 + 数据层 + UI + 五层递进排班引擎 |
| v1.1.0 | 2026-05-10 | Phase 7-8：Excel 导入导出 + 轮换池导航 + 哨位搜索 + CST 持久化 |
| v1.2.0 | 2026-05-11 | Phase 9：Delivery 收尾 — 空状态补丁 + Release 构建 + CHANGELOG |

### 当前阶段

Phase 1-9 **全部完成**。详见 [PROJECT_STATUS.md](./PROJECT_STATUS.md) 和 [TODO.md](./TODO.md)。

### 已知限制

- Dashboard 快速操作按钮未接入真实功能
- CustomStatusTemplate 缺少 Provider / UI 页面
- predictConflicts 冲突预警未实现（ConflictDetector 已覆盖核心冲突检测）

## 测试

```bash
# 运行全部测试
flutter test

# 运行指定测试文件
flutter test test/domain/services/scheduling_matching_test.dart
flutter test test/domain/services/fairness_calculator_test.dart
flutter test test/data/repositories/import_export_test.dart
```

| 测试套件 | 用例数 | 说明 |
|----------|--------|------|
| scheduling_matching_test | 13 | 军衔 / 职责匹配逻辑 |
| fairness_calculator_test | 12 | 公平积分计算 |
| multi_day_scheduling_test | 7 | 多日排班算法 |
| recommend_substitutes_test | — | 替补推荐 |
| import_export_test | 7 | Excel 导入导出 |
| 实体测试 | 3 | Personnel / Post / Schedule |

## 构建

```bash
# Release 构建
flutter build windows --release

# 输出路径
build/windows/x64/runner/Release/schedule_system_plus.exe
```

## 许可证

内部系统，不公开发布。
