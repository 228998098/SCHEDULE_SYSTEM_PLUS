import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_animations.dart';

class AppNavigationBar extends StatefulWidget {
  final String currentRoute;
  const AppNavigationBar({super.key, required this.currentRoute});

  @override
  State<AppNavigationBar> createState() => _AppNavigationBarState();
}

class _AppNavigationBarState extends State<AppNavigationBar>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;

  static const _navItems = [
    _NavItem(path: '/dashboard', label: '仪表盘', icon: Icons.dashboard_rounded),
    _NavItem(path: '/today-duty', label: '今日值班', icon: Icons.today_rounded),
    _NavItem(path: '/scheduling', label: '排班管理', icon: Icons.schedule_rounded),
    _NavItem(path: '/personnel', label: '人员管理', icon: Icons.people_outline_rounded),
    _NavItem(path: '/posts', label: '哨位管理', icon: Icons.security_rounded),
    _NavItem(path: '/rotation-pool', label: '轮换池', icon: Icons.repeat_rounded),
    _NavItem(path: '/statistics', label: '统计分析', icon: Icons.bar_chart_rounded),
    _NavItem(path: '/settings', label: '系统设置', icon: Icons.settings_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: AppAnimations.slow,
    );
    _expandAnimation = Tween<double>(
      begin: AppConstants.navCollapsedWidth,
      end: AppConstants.navExpandedWidth,
    ).animate(CurvedAnimation(
      parent: _expandController,
      curve: AppAnimations.defaultCurve,
    ));
    _expandController.value = 1.0;
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _expandAnimation,
      builder: (context, child) {
        return Container(
          width: _expandAnimation.value,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              right: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppConstants.spacingLg),
              // 品牌区
              _buildBrand(),
              const SizedBox(height: AppConstants.spacingLg),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: AppConstants.spacingSm),
              // 导航项
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.spacingSm,
                  ),
                  children: _navItems.map(_buildNavItem).toList(),
                ),
              ),
              // 底部版本
              const Divider(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingMd,
                  vertical: AppConstants.spacingMd,
                ),
                child: Text(
                  _isExpanded ? 'v1.0 · 指挥中心' : 'v1',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textHint,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBrand() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMd),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: AppColors.textOnPrimary,
              size: 20,
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(width: AppConstants.spacingSm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '智能排班',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'SCHEDULE SYSTEM',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Spacer(),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  _isExpanded
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(_NavItem item) {
    final isSelected = widget.currentRoute == item.path;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSm,
        vertical: 1,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(item.path),
          borderRadius: BorderRadius.circular(4),
          hoverColor: AppColors.primaryMuted,
          child: AnimatedContainer(
            duration: AppAnimations.fast,
            curve: AppAnimations.defaultCurve,
            padding: EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMd,
              vertical: AppConstants.spacingSm + 4,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryMuted : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: isSelected
                  ? const Border(
                      left: BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textHint,
                ),
                if (_isExpanded) ...[
                  const SizedBox(width: AppConstants.spacingMd),
                  Expanded(
                    child: Text(
                      item.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isSelected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSelected)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ],
            ),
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
