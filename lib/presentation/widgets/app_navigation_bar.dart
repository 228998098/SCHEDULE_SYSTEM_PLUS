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
