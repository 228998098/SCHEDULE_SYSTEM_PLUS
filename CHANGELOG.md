# CHANGELOG

## [1.2.0] — 2026-05-11

### Added
- Dashboard 空状态引导：无人员/哨位数据时显示录入引导卡片
- Scheduling 整月无排班提示：日历无数据时显示排班引导提示

### Changed
- `Phase 9a`: 交付收尾 — 空错态补丁

---

## [1.1.0] — 2026-05-10

### Added
- Excel 人员导入（.xlsx 读取 + 列名映射 + 校验 + 状态映射）
- Excel 人员导出（生成 .xlsx，中文表头 8 列）
- 统计报表 Excel 导出（键值对格式）
- 轮换池页面接入主导航菜单
- 哨位管理搜索框（名称 + 岗位匹配） + 必设筛选下拉
- CustomStatusTemplate 数据持久化（SQLite CRUD + Repository）
- V4 数据库迁移（custom_status_templates 表）
- import_export_test 7 个测试用例

### Changed
- `Phase 7`: 数据进出 — ImportExportRepositoryImpl 完整实现
- `Phase 8a`: 体验补齐 — 轮换池导航接入
- `Phase 8b`: 体验补齐 — 哨位搜索筛选
- `Phase 8c`: 体验补齐 — CustomStatusTemplate Repository
- DB 版本 `3 → 4`

---

## [1.0.0] — 2026-05-09

### Added
- 项目基座：Clean Architecture (presentation/domain/data/core) 分层
- OLED Command Center 暗色主题系统（JetBrains Mono / IBM Plex Sans 字体）
- go_router ShellRoute 路由（7 页面 + 可折叠左侧导航栏 LED 指示条）
- 6 个领域实体（Personnel/Post/Schedule/Duty/RotationPool/CustomStatusTemplate）
- 3 个值对象（PoolTimeRange / ConstraintTemplate / SchedulingRulesOverrides）
- 8 个 Repository 接口 + SQLite 实现（6 表 + 索引）
- 9 个 Riverpod Provider
- 7 个完整页面（Dashboard / Personnel / Posts / Duty / Scheduling / RotationPool / Statistics）
- 13 个 Widget 组件（MetricCard / ScheduleCalendar / SkeletonLoader 等）
- PersonnelForm 全量重写（军衔下拉 + 岗位 FilterChip + 状态联动不可用时段 8 级）
- PostForm 补齐 13/13 字段
- PersonnelPage 搜索 + 状态下拉 + 军衔下拉 + 复选框批量操作
- fl_chart 统计分析图表

### Added — 排班引擎（五层递进算法）
- SchedulingService 抽象接口 + SchedulingServiceImpl 实现
- ConflictDetector 独立服务（ConflictResult + 缓存预加载 + 同时段哨位分组互斥）
- FairnessCalculator（昼夜分离 / 30 天窗口 / 午休 1.5x / 夜班 2.5x / 凌晨 1.3x / 节假日 2.0x）
- 真 DFS 回溯算法（_backtrackSearch / _enumerateCombinations / _scheduleGroupWithBacktracking）
- 五层递进策略：数据准备 → 固定分配 → 智能填充 → 冲突回溯 → 极限兜底
- 6 项硬约束（状态 / 不可用时间 / 新兵 / 技能 / 连哨 / 同班）
- 5 项软约束（连哨 / 夜早连续 / 同班 / 最小休息 / 公平平衡）
- 周末加成：周六 ×1.2 / 周日 ×1.5（可配置）
- 连续值班检测：getConsecutiveDays / getConsecutiveDaysMap
- 替补推荐：recommendSubstitutes（公平积分最低前 5 名）
- 自定义值班时段：FixedShiftPeriod 多时段添加/编辑/删除

### Added — 公平性分析
- autoSchedule 多日排班（逐日循环 + 跨日持久化 + 日期间公平积分传递）
- getFairnessAlerts 公平性警报（阈值检查 + 按人员分项分数）
- AutoScheduleResult + DailyScheduleSummary + FairnessAlert 实体
- 指数衰减公平积分 + 有效天数平均

### Added — 数据模型扩展
- Personnel 扩展：rank / squad / platoon / status / dutyRoles / isNewRecruit / recruitGraceDays
- 军衔体系：16 级军事军衔常量（military_ranks.dart）
- 岗位职责匹配模式（dutyRole）
- 状态枚举扩展：在岗/休假/请假/外出/轮休/训练/连值班员/自定义
- CustomShiftSlot 扩展：affectsLunch / affectsRest 元数据
- SchedulingRules 扩展：maxShiftsPerDay / maxConsecutiveDays 等 7 字段
- weekendBonusConfig：saturdayBonusMultiplier / sundayBonusMultiplier

### Added — 数据库迁移
- V1：初始表结构（personnel / posts / schedules / duties / today_duties / scheduling_rules）
- V2：rotation_pools 表 + scheduling_rules 7 字段扩展
- V3：saturday_bonus_multiplier / sunday_bonus_multiplier

### Added — 测试
- 13 个匹配逻辑专项测试
- 12 个 fairness_calculator 测试
- 7 个 multi_day_scheduling 测试
- 23 个数据层测试
- CI 门禁：flutter analyze 0e/0w · flutter test 64/64

### Changed
- `Phase 1-4`: 排班引擎四阶段算法升级完成
- Personnel.dutyRoleIds → dutyRoles(List\<String\>) 重构

---

## 版本命名约定

| 版本号 | 范围 |
|--------|------|
| 1.x.x | Windows Desktop 内网版 |
| x.Y.x | 功能阶段发布 |
| x.x.Z | 修复/补丁 |

## 架构

- Clean Architecture：presentation → domain ← data ← core
- 状态管理：flutter_riverpod
- 数据持久化：sqflite (SQLite)
- 路由：go_router
- 测试框架：flutter_test
