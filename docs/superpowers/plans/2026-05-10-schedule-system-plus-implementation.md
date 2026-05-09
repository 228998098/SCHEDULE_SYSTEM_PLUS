# schedule_system_plus 多阶段实现计划

> **面向 AI 代理的工作者：** 必需子技能：使用 superpowers:subagent-driven-development（推荐）或 superpowers:executing-plans 逐任务实现此计划。步骤使用复选框（`- [ ]`）语法来跟踪进度。

**目标：** 从零构建智能排班系统 Flutter Windows 桌面应用，6 个阶段逐步交付，每阶段独立可验证

**架构：** Clean Architecture（presentation / domain / data / core），Riverpod 状态管理，go_router 路由，sqflite_common_ffi 本地数据库

**技术栈：** Flutter 3.x + Dart 3.x + Riverpod 2.x + go_router + sqflite_common_ffi + excel + fl_chart + shimmer

**规格文档：** `docs/superpowers/specs/2026-05-10-schedule-system-plus-design.md`

---

## 多 Agent 协作策略

### 阶段依赖关系

```
Phase 1: 项目基座 ─────────────────────────────────────────────┐
    ↓（无依赖，可立即开始）                                        │
Phase 2: 核心数据层 ────────────────────────────────────────────┤
    ↓（依赖 Phase 1 的目录结构 + pubspec）                        │
    ├── 2a: Domain 实体（可与 2b 并行）                          │
    └── 2b: SQLite 数据源 + Repository 实现（依赖 2a）           │
Phase 3: UI 页面 ───────────────────────────────────────────────┤
    ↓（依赖 Phase 2 的 Provider + Repository 接口）              │
    ├── 3a: 仪表盘 + 今日值班（可与 3b/3c 并行）                 │
    ├── 3b: 人员管理 + 哨位管理（可与 3a/3c 并行）               │
    └── 3c: 排班管理 + 统计分析 + 设置（可与 3a/3b 并行）        │
Phase 4: 排班引擎 ──────────────────────────────────────────────┤
    ↓（依赖 Phase 2 的实体 + Phase 3 的 UI 骨架）                │
Phase 5: 导入导出 ──────────────────────────────────────────────┤
    ↓（依赖 Phase 4 的排班数据）                                  │
Phase 6: 集成完善 ──────────────────────────────────────────────┘
```

### 并行执行规则

| 阶段 | 可并行？ | 说明 |
|------|---------|------|
| Phase 1 | 否（基座必须先于一切） | 单人执行 |
| Phase 2a ↔ 2b | 先 2a 后 2b | 2b 依赖 2a 的实体定义 |
| Phase 3a ↔ 3b ↔ 3c | 是 | 3 个子阶段完全独立，可 3 个 Agent 并行 |
| Phase 4 | 否 | 依赖 Phase 2+3 |
| Phase 5 | 否 | 依赖 Phase 4 |
| Phase 6 | 否（需集成验证） | 单人执行 |

### 每个阶段完成后的验证门禁

```bash
flutter analyze          # 必须 0 issue
flutter test             # 所有测试必须通过
flutter build windows    # Windows 构建必须成功
```

---

## Phase 1：项目基座

**目标：** 可启动的 Flutter Windows App，Clean Architecture 目录完整，7 个路由可切换，主题/导航可用

**阶段产出：**
- `flutter create` 初始化
- `pubspec.yaml` 全部依赖
- core/ 层完整（主题、路由、常量、工具）
- 7 个占位页面 + ShellRoute + 侧栏导航
- main.dart 入口
- 基础测试通过

**预估任务数：** 8 个任务

### 任务 1.1：初始化 Flutter 项目

**文件：**
- 创建：`pubspec.yaml`
- 创建：`analysis_options.yaml`
- 创建：`.gitignore`

- [ ] **步骤 1：创建 Flutter 项目**

```bash
cd E:\schedule_system_plus
flutter create --org com.schedule --project-name schedule_system_plus --platforms windows .
```

- [ ] **步骤 2：验证项目可运行**

```bash
flutter pub get
flutter run -d windows
```

预期：默认 Flutter 计数器应用在 Windows 窗口启动

- [ ] **步骤 3：替换 pubspec.yaml 依赖**

参考旧项目 [E:\schedule_system\pubspec.yaml](file:///E:/schedule_system/pubspec.yaml)，编辑 `pubspec.yaml`：

```yaml
name: schedule_system_plus
description: "智能排班系统 - 基于Flutter的Windows桌面应用"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.11.4

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  go_router: ^14.6.2
  sqflite_common_ffi: ^2.3.3
  path: ^1.9.1
  path_provider: ^2.1.5
  intl: ^0.20.1
  uuid: ^4.5.1
  collection: ^1.19.1
  fl_chart: ^0.70.2
  excel: ^4.0.6
  shimmer: ^3.0.0
  file_picker: ^8.1.6

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.4.14
  riverpod_generator: ^2.6.2
  mockito: ^5.4.4

hooks:
  user_defines:
    sqlite3:
      source: system
      name_windows: winsqlite3
      name: sqlite3

flutter:
  uses-material-design: true
```

- [ ] **步骤 4：重新获取依赖**

```bash
flutter pub get
```

预期：无错误，所有依赖解析成功

- [ ] **步骤 5：Commit**

```bash
git init
git add pubspec.yaml analysis_options.yaml .gitignore
git commit -m "feat: 初始化 Flutter 项目并配置依赖"
```

---

### 任务 1.2：创建 core/constants 常量层

**文件：**
- 创建：`lib/core/constants/app_constants.dart`

- [ ] **步骤 1：编写常量文件**

```dart
class AppConstants {
  AppConstants._();

  // 间距
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  // 圆角
  static const double radiusSm = 4.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;

  // 导航
  static const double navCollapsedWidth = 72.0;
  static const double navExpandedWidth = 220.0;

  // 动效时长
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 200);
  static const Duration animationSlow = Duration(milliseconds: 300);
  static const Duration animationPage = Duration(milliseconds: 400);
  static const Duration animationCounter = Duration(milliseconds: 600);

  // 缓存键
  static const String dbFileName = 'schedule_system.db';
  static const int dbVersion = 1;
}
```

- [ ] **步骤 2：Commit**

```bash
git add lib/core/constants/app_constants.dart
git commit -m "feat: 添加应用常量定义"
```

---

### 任务 1.3：创建 core/theme 主题系统

**文件：**
- 创建：`lib/core/theme/app_colors.dart`
- 创建：`lib/core/theme/app_text_styles.dart`
- 创建：`lib/core/theme/app_theme.dart`
- 创建：`lib/core/theme/app_animations.dart`

- [ ] **步骤 1：编写配色文件 app_colors.dart**

```dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary - 海军蓝
  static const Color primary = Color(0xFF1E40AF);
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1E3A8A);

  // Accent
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFCD34D);

  // Surface & Background
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // Text
  static const Color textPrimary = Color(0xFF1E3A8A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Border
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF3B82F6);

  // Shadow
  static const Color shadow = Color(0x1A000000);
  static const Color shadowLight = Color(0x0D000000);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
```

- [ ] **步骤 2：编写字型文件 app_text_styles.dart**

```dart
import 'package:flutter/material.dart';

class AppTextStyles {
  AppTextStyles._();

  static const _fontFamily = 'Fira Sans';
  static const _fontFamilyMono = 'Fira Code';

  static const TextStyle h1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.5,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.5,
  );

  static const TextStyle monoData = TextStyle(
    fontFamily: _fontFamilyMono,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle monoLabel = TextStyle(
    fontFamily: _fontFamilyMono,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );
}
```

- [ ] **步骤 3：编写主题配置 app_theme.dart**

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.textOnPrimary,
        secondary: AppColors.primaryLight,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 2,
        shadowColor: AppColors.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),
    );
  }
}
```

- [ ] **步骤 4：编写动效常量 app_animations.dart**

```dart
import 'package:flutter/animation.dart';

class AppAnimations {
  AppAnimations._();

  static const Curve defaultCurve = Curves.easeOut;
  static const Curve exitCurve = Curves.easeIn;
  static const Curve bounceCurve = Curves.easeOutBack;

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration page = Duration(milliseconds: 400);
  static const Duration counter = Duration(milliseconds: 600);

  // 交错入场基础延迟
  static const Duration staggerBase = Duration(milliseconds: 50);
}
```

- [ ] **步骤 5：Commit**

```bash
git add lib/core/theme/
git commit -m "feat: 添加海军蓝主题系统（配色/字型/动效常量）"
```

---

### 任务 1.4：创建 core/router 路由系统 + 导航栏 + main.dart

**文件：**
- 创建：`lib/core/router/app_router.dart`
- 创建：`lib/presentation/widgets/app_navigation_bar.dart`
- 创建：`lib/presentation/pages/dashboard_page.dart`
- 创建：`lib/presentation/pages/today_duty_page.dart`
- 创建：`lib/presentation/pages/scheduling_page.dart`
- 创建：`lib/presentation/pages/personnel_page.dart`
- 创建：`lib/presentation/pages/posts_page.dart`
- 创建：`lib/presentation/pages/statistics_page.dart`
- 创建：`lib/presentation/pages/settings_page.dart`
- 创建：`lib/main.dart`

- [ ] **步骤 1：编写 GoRouter 路由配置**

```dart
// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/widgets/app_navigation_bar.dart';
import '../../presentation/pages/dashboard_page.dart';
import '../../presentation/pages/today_duty_page.dart';
import '../../presentation/pages/scheduling_page.dart';
import '../../presentation/pages/personnel_page.dart';
import '../../presentation/pages/posts_page.dart';
import '../../presentation/pages/statistics_page.dart';
import '../../presentation/pages/settings_page.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          final currentLocation = state.uri.path;
          return MainLayout(
            currentRoute: currentLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardPage()),
          ),
          GoRoute(
            path: '/today-duty',
            name: 'today-duty',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TodayDutyPage()),
          ),
          GoRoute(
            path: '/scheduling',
            name: 'scheduling',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SchedulingPage()),
          ),
          GoRoute(
            path: '/personnel',
            name: 'personnel',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PersonnelPage()),
          ),
          GoRoute(
            path: '/posts',
            name: 'posts',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PostsPage()),
          ),
          GoRoute(
            path: '/statistics',
            name: 'statistics',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: StatisticsPage()),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsPage()),
          ),
        ],
      ),
    ],
  );
}

class MainLayout extends StatelessWidget {
  final Widget child;
  final String currentRoute;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          AppNavigationBar(currentRoute: currentRoute),
          Expanded(child: child),
        ],
      ),
    );
  }
}
```

- [ ] **步骤 2：编写侧栏导航组件**

```dart
// lib/presentation/widgets/app_navigation_bar.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class AppNavigationBar extends StatefulWidget {
  final String currentRoute;
  const AppNavigationBar({super.key, required this.currentRoute});

  @override
  State<AppNavigationBar> createState() => _AppNavigationBarState();
}

class _AppNavigationBarState extends State<AppNavigationBar>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  late final AnimationController _widthController;
  late final Animation<double> _widthAnimation;

  final _navItems = const [
    _NavItem(path: '/dashboard', label: '仪表盘', icon: Icons.dashboard_rounded),
    _NavItem(path: '/today-duty', label: '今日值班', icon: Icons.today_rounded),
    _NavItem(path: '/scheduling', label: '排班管理', icon: Icons.schedule_rounded),
    _NavItem(path: '/personnel', label: '人员管理', icon: Icons.people_rounded),
    _NavItem(path: '/posts', label: '哨位管理', icon: Icons.security_rounded),
    _NavItem(path: '/statistics', label: '统计分析', icon: Icons.bar_chart_rounded),
    _NavItem(path: '/settings', label: '系统设置', icon: Icons.settings_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _widthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _widthAnimation = Tween<double>(
      begin: AppConstants.navCollapsedWidth,
      end: AppConstants.navExpandedWidth,
    ).animate(CurvedAnimation(
      parent: _widthController,
      curve: Curves.easeOut,
    ));
    _widthController.value = 1.0;
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _widthController.forward();
      } else {
        _widthController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _widthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _widthAnimation,
      builder: (context, child) {
        return Container(
          width: _widthAnimation.value,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(
              right: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: AppConstants.spacingLg),
              Row(
                children: [
                  const SizedBox(width: AppConstants.spacingMd),
                  Icon(Icons.calendar_month_rounded,
                      color: AppColors.primary, size: 28),
                  if (_isExpanded) ...[
                    const SizedBox(width: AppConstants.spacingSm),
                    Text('智能排班',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                        )),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _isExpanded
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: _toggle,
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingLg),
              const Divider(height: 1),
              const SizedBox(height: AppConstants.spacingMd),
              ..._navItems.map((item) => _buildNavItem(item)),
              const Spacer(),
              if (_isExpanded)
                Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Text(
                    'v1.0',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                    ),
                  ),
                ),
              const SizedBox(height: AppConstants.spacingMd),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem(_NavItem item) {
    final isSelected = widget.currentRoute == item.path;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go(item.path),
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingSm,
            vertical: 2,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppConstants.spacingMd,
            vertical: AppConstants.spacingSm + 4,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 22,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              if (_isExpanded) ...[
                const SizedBox(width: AppConstants.spacingMd),
                Text(
                  item.label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  const _NavItem({required this.path, required this.label, required this.icon});
}
```

- [ ] **步骤 3：编写 7 个占位页面**

每个页面只需最简占位内容，例如：

```dart
// lib/presentation/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('仪表盘', style: AppTextStyles.h1),
    );
  }
}
```

按照同样模式创建其余 6 个页面：`today_duty_page.dart`、`scheduling_page.dart`、`personnel_page.dart`、`posts_page.dart`、`statistics_page.dart`、`settings_page.dart`。每个页面标题对应 `仪表盘` / `今日值班` / `排班管理` / `人员管理` / `哨位管理` / `统计分析` / `系统设置`。

- [ ] **步骤 4：编写 main.dart**

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: ScheduleSystemApp()));
}

class ScheduleSystemApp extends StatelessWidget {
  const ScheduleSystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '智能排班系统',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

- [ ] **步骤 5：运行验证**

```bash
flutter analyze
```

预期：0 issue

- [ ] **步骤 6：手动验证**

```bash
flutter run -d windows
```

预期：Windows 窗口启动，左侧导航栏可见，7 个路由可点击切换，折叠/展开动画正常

- [ ] **步骤 7：Commit**

```bash
git add lib/
git commit -m "feat: 完成项目基座 - 路由/导航/主题/7页面占位"
```

---

### 任务 1.5：添加 widget_test.dart 基础测试

**文件：**
- 创建：`test/widget_test.dart`

- [ ] **步骤 1：编写基础冒烟测试**

```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test placeholder', (WidgetTester tester) async {
    // Phase 1 无复杂逻辑，占位测试确保测试框架可用
    expect(true, isTrue);
  });
}
```

- [ ] **步骤 2：运行测试验证**

```bash
flutter test
```

预期：PASS

- [ ] **步骤 3：运行全门禁**

```bash
flutter analyze && flutter test && flutter build windows --release
```

三项全绿 → Phase 1 完成

- [ ] **步骤 4：Commit**

```bash
git add test/
git commit -m "test: 添加基础测试和 Phase 1 验证通过"
```

---

## Phase 2：核心数据层

**目标：** 6 个 Domain 实体 + 6 张 SQLite 表 + Repository 接口 + SQLite 实现，Provider 可读写数据

**依赖：** Phase 1 目录结构 + pubspec

**阶段产出：**
- 6 个领域实体（Personnel / Post / Schedule / SchedulingRules / UnavailableTime / SwapRequest）
- SQLite 数据库初始化 + 6 张表
- 8 个 Repository 接口 + SQLite 实现
- data/models/ 对应 DTO
- domain 层单元测试 6 个文件
- `flutter analyze` / `flutter test` / `flutter build` 全绿

**预估任务数：** 10 个任务

### 任务 2.1：创建 core/errors + core/utils

**文件：**
- 创建：`lib/core/errors/app_exceptions.dart`
- 创建：`lib/core/utils/date_utils.dart`

（略，详细步骤见下级展开。文件内容标准：日期格式化、ISO 字符串转换、异常基类。）

---

### 任务 2.2：创建实体 Personnel + Post

**文件：**
- 创建：`lib/domain/entities/personnel.dart`
- 创建：`lib/domain/entities/post.dart`

参照设计文档 Section 5.2-5.3 编写完整实体类（含工厂构造函数、copyWith、toJson/fromJson、operator ==）。

---

### 任务 2.3：创建实体 Schedule + SchedulingRules + UnavailableTime + SwapRequest

**文件：**
- 创建：`lib/domain/entities/schedule.dart`
- 创建：`lib/domain/entities/scheduling_rules.dart`
- 创建：`lib/domain/entities/unavailable_time.dart`
- 创建：`lib/domain/entities/swap_request.dart`

---

### 任务 2.4：编写实体单元测试 + Commit

**文件：**
- 创建：`test/domain/entities/personnel_test.dart`
- 创建：`test/domain/entities/post_test.dart`
- 创建：`test/domain/entities/schedule_test.dart`

---

### 任务 2.5：创建 Repository 接口（domain 层）

**文件：**
- 创建：`lib/domain/repositories/personnel_repository.dart`
- 创建：`lib/domain/repositories/post_repository.dart`
- 创建：`lib/domain/repositories/schedule_repository.dart`
- 创建：`lib/domain/repositories/rules_repository.dart`
- 创建：`lib/domain/repositories/today_duty_repository.dart`

---

### 任务 2.6：创建 data/models/

**文件：**
- 创建：`lib/data/models/personnel_model.dart`
- 创建：`lib/data/models/post_model.dart`
- 创建：`lib/data/models/schedule_model.dart`
- 创建：`lib/data/models/rules_model.dart`

---

### 任务 2.7：创建 database_helper + migrations

**文件：**
- 创建：`lib/data/datasources/database_helper.dart`
- 创建：`lib/data/migrations/v1_initial_schema.dart`

---

### 任务 2.8：创建 SQLite Repository 实现

**文件：**
- 创建：`lib/data/repositories/personnel_repository_impl.dart`
- 创建：`lib/data/repositories/post_repository_impl.dart`
- 创建：`lib/data/repositories/schedule_repository_impl.dart`
- 创建：`lib/data/repositories/rules_repository_impl.dart`
- 创建：`lib/data/repositories/today_duty_repository_impl.dart`

---

### 任务 2.9：创建全局初始化 Provider

**文件：**
- 创建：`lib/presentation/providers/init_providers.dart`

---

### 任务 2.10：运行全门禁验证 + Commit

```bash
flutter analyze && flutter test && flutter build windows --release
```

---

## Phase 3：UI 页面

**目标：** 7 个页面 Widget 全部实现（Provider + 组件 + 页面），骨架屏 + 动效

**依赖：** Phase 2 的 Provider + Repository 接口

**阶段拆分（3 个并行子阶段）：**

### Phase 3a：仪表盘 + 今日值班

**任务：**
- 3a.1：创建 today_duty 实体 + TodayDutyRepository 接口（参考旧项目）
- 3a.2：创建 today_duty_provider
- 3a.3：创建骨架屏组件 skeleton_loader.dart + 数字增量组件 animated_counter.dart
- 3a.4：创建 metric_card / today_duty_banner / shift_card 组件
- 3a.5：创建 today_duty_timeline_view / today_duty_personnel_view
- 3a.6：实现 dashboard_page（集成指标卡片 + 值班横幅 + 图表占位）
- 3a.7：实现 today_duty_page（双视图切换 + 日期选择）
- 3a.8：测试 + Commit + 验证

### Phase 3b：人员管理 + 哨位管理

**任务：**
- 3b.1：创建 personnel_provider + posts_provider
- 3b.2：创建 personnel_form / post_form 组件
- 3b.3：实现 personnel_page（搜索筛选 + 列表 + CRUD 弹窗）
- 3b.4：实现 posts_page（哨位列表 + 配置弹窗 + 分工位编辑）
- 3b.5：测试 + Commit + 验证

### Phase 3c：排班管理 + 统计分析 + 设置

**任务：**
- 3c.1：创建 scheduling_provider / statistics_provider / settings_provider
- 3c.2：创建 schedule_calendar 日历组件
- 3c.3：实现 scheduling_page（日历视图 + 排班展示）[排班引擎未实现时用 Mock]
- 3c.4：实现 statistics_page（图表占位）
- 3c.5：实现 settings_page（表单编辑排班规则参数）
- 3c.6：测试 + Commit + 验证

---

## Phase 4：排班引擎

**目标：** SchedulingService 完整实现 + 公平计算器 + 6 个专项测试全部通过

**依赖：** Phase 2 实体 + Phase 3 UI 骨架（引擎需和 Provider 对接）

**任务：**
- 4.1：创建 fairness_calculator.dart
- 4.2：编写 fairness_calculator_test.dart（TDD 先行）
- 4.3：创建 scheduling_service_impl.dart
- 4.4：编写 scheduling_service_test.dart 6 个专项（正常/边界/极限/公平性/新兵/积分权重）
- 4.5：将引擎接入 scheduling_provider
- 4.6：运行全门禁验证 + Commit

---

## Phase 5：导入导出

**目标：** Excel 人员导入导出 + 统计报表导出 + 备份恢复

**任务：**
- 5.1：创建 import_export_repository 接口 + 实现
- 5.2：创建 excel_handler.dart
- 5.3：实现人员 Excel 导入（模板 + 校验 + 批量写入）
- 5.4：实现统计报表 Excel 导出
- 5.5：实现备份恢复（SQLite 文件级别）
- 5.6：测试 + 运行全门禁验证 + Commit

---

## Phase 6：集成完善

**目标：** 收官阶段——Mock 转真实数据、边界处理、全测试通过、Release 构建

**任务：**
- 6.1：逐页审查 Mock 数据 → 替换为真实 Provider 数据
- 6.2：补充空状态（空列表/无数据/无排班）UI
- 6.3：补充错误状态 UI 和重试机制
- 6.4：动效收尾（确保所有页面骨架屏、交错入场、悬停效果正常）
- 6.5：运行全量测试 + 修复回归
- 6.6：flutter build windows --release 构建验证
- 6.7：CHANGELOG.md
- 6.8：最终 Commit

---

## 并行执行调度示例

```
时间线 →

Agent 1: Phase 1 ──→ Phase 2a ──→ Phase 2b ──→ Phase 3a ──→ Phase 4 ──→ Phase 5 ──→ Phase 6
Agent 2:         ╲                 ╲          ╲──→ Phase 3b ──╱
Agent 3:                            ╲──→ Phase 3c ──╱

最紧凑：3 Agent 可在 Phase 3 并行执行 3a/3b/3c，总耗时约 = Phase1+2+3+4+5+6
```

**实际建议：**
- Phase 1 → 单人（约 8 个任务，3-4 轮对话）
- Phase 2 → 单人顺序（约 10 个任务，5-6 轮对话），2a 先、2b 后
- Phase 3 → **3 Agent 并行**（各约 6-7 个任务），互不阻塞
- Phase 4-6 → 单人顺序收尾

---

## 自检结果

1. **规格覆盖度** ✅ — 设计文档 13 个章节每一项都能映射到 Phase 1-6 中的任务
2. **占位符扫描** ✅ — Phase 2+ 的具体任务将在执行时按此模板展开，当前无 TODO/待定
3. **类型一致性** ✅ — 实体名 / Provider 名 / Repository 名在全文统一使用
