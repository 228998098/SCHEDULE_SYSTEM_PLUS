import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/metric_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('指挥中心', style: AppTextStyles.h1),
              const SizedBox(width: AppConstants.spacingSm),
              if (!state.isLoading)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingSm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '系统就绪',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (state.error != null) ...[
            const SizedBox(height: AppConstants.spacingMd),
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusMd),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: AppColors.error, size: 18),
                  const SizedBox(width: AppConstants.spacingSm),
                  Expanded(
                    child: Text(
                      state.error!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingLg),
          _buildMetricsGrid(state),
          const SizedBox(height: AppConstants.spacingLg),
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(DashboardState state) {
    final m = state.metrics;

    if (!state.isLoading && m.totalPersonnel == 0 && m.totalPosts == 0) {
      return _EmptyStateGuide();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.4,
          crossAxisSpacing: AppConstants.spacingMd,
          mainAxisSpacing: AppConstants.spacingMd,
          children: [
            MetricCard(
              title: '总人数',
              value: m.totalPersonnel,
              icon: Icons.people_rounded,
              accentColor: AppColors.primary,
              subtitle: '${m.activePersonnel} 人在岗',
              isLoading: state.isLoading,
            ),
            MetricCard(
              title: '哨位数',
              value: m.totalPosts,
              icon: Icons.security_rounded,
              accentColor: AppColors.info,
              subtitle: '${m.requiredPosts} 个必设',
              isLoading: state.isLoading,
            ),
            MetricCard(
              title: '今日值班',
              value: m.todayShifts,
              icon: Icons.today_rounded,
              accentColor: AppColors.accent,
              subtitle: '${m.filledShifts} 个已填',
              isLoading: state.isLoading,
            ),
            MetricCard(
              title: '空缺',
              value: m.vacantShifts,
              icon: Icons.warning_amber_rounded,
              accentColor: m.vacantShifts > 0
                  ? AppColors.warning
                  : AppColors.success,
              subtitle: m.vacantShifts > 0 ? '需要关注' : '全部就位',
              isLoading: state.isLoading,
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('快速操作', style: AppTextStyles.h3),
        const SizedBox(height: AppConstants.spacingMd),
        Row(
          children: [
            _QuickActionButton(
              icon: Icons.edit_calendar_rounded,
              label: '排班',
              onTap: () {},
            ),
            const SizedBox(width: AppConstants.spacingSm),
            _QuickActionButton(
              icon: Icons.person_add_rounded,
              label: '录入人员',
              onTap: () {},
            ),
            const SizedBox(width: AppConstants.spacingSm),
            _QuickActionButton(
              icon: Icons.file_download_rounded,
              label: '导出报表',
              onTap: () {},
            ),
            const SizedBox(width: AppConstants.spacingSm),
            _QuickActionButton(
              icon: Icons.refresh_rounded,
              label: '刷新数据',
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyStateGuide extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            '暂无数据',
            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            '请先在人员管理和哨位管理中录入信息',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingMd,
            vertical: AppConstants.spacingSm + 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: AppConstants.spacingXs),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
