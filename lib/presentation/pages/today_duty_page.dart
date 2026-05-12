import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/today_duty_provider.dart';
import '../widgets/today_duty_banner.dart';
import '../widgets/today_duty_timeline_view.dart';
import '../widgets/today_duty_personnel_view.dart';
import '../widgets/skeleton_loader.dart';

class TodayDutyPage extends ConsumerWidget {
  const TodayDutyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayDutyProvider);
    final notifier = ref.read(todayDutyProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('今日值班', style: AppTextStyles.h1),
              const Spacer(),
              _viewModeToggle(state, notifier),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          _dateSelector(context, state, notifier),
          const SizedBox(height: AppConstants.spacingLg),
          TodayDutyBanner(
            date: state.selectedDate,
            totalShifts: state.totalShifts,
            filledShifts: state.filledShifts,
            vacantShifts: state.vacantShifts,
            dutyPersonnel: state.dutyPersonnel,
          ),
          const SizedBox(height: AppConstants.spacingLg),
          if (state.isLoading)
            const SkeletonList(itemCount: 4, shrinkWrap: true)
          else if (state.error != null)
            _errorWidget(state.error!)
          else if (state.viewMode == TodayDutyViewMode.timeline)
            TodayDutyTimelineView(
              schedules: state.schedules,
              personnelNames: _buildPersonnelNameMap(state),
            )
          else
            TodayDutyPersonnelView(
              personnel: state.dutyPersonnel,
            ),
        ],
      ),
    );
  }

  Widget _viewModeToggle(TodayDutyState state, TodayDutyNotifier notifier) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewModeChip(
            label: '时间线',
            icon: Icons.timeline_rounded,
            isSelected: state.viewMode == TodayDutyViewMode.timeline,
            onTap: () {
              if (state.viewMode != TodayDutyViewMode.timeline) {
                notifier.toggleViewMode();
              }
            },
          ),
          _ViewModeChip(
            label: '人员',
            icon: Icons.people_rounded,
            isSelected: state.viewMode == TodayDutyViewMode.personnel,
            onTap: () {
              if (state.viewMode != TodayDutyViewMode.personnel) {
                notifier.toggleViewMode();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _dateSelector(BuildContext context, TodayDutyState state, TodayDutyNotifier notifier) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 20),
          onPressed: () {
            notifier.setDate(
              state.selectedDate.subtract(const Duration(days: 1)),
            );
          },
          style: IconButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: state.selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) notifier.setDate(picked);
          },
          child: Text(
            '${state.selectedDate.year}-${state.selectedDate.month.toString().padLeft(2, '0')}-${state.selectedDate.day.toString().padLeft(2, '0')}',
            style: AppTextStyles.h2,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right_rounded, size: 20),
          onPressed: () {
            notifier.setDate(
              state.selectedDate.add(const Duration(days: 1)),
            );
          },
          style: IconButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.today_rounded, size: 20),
          onPressed: () => notifier.setDate(DateTime.now()),
          style: IconButton.styleFrom(
            foregroundColor: AppColors.primary,
          ),
          tooltip: '回到今天',
        ),
      ],
    );
  }

  Widget _errorWidget(String error) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 32),
          const SizedBox(height: AppConstants.spacingSm),
          Text(error, style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
        ],
      ),
    );
  }

  Map<int, String> _buildPersonnelNameMap(TodayDutyState state) {
    final map = <int, String>{};
    for (final p in state.dutyPersonnel) {
      if (p.id != null) map[p.id!] = p.name;
    }
    return map;
  }
}

class _ViewModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ViewModeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMd,
          vertical: AppConstants.spacingSm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryMuted : Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.primary : AppColors.textHint,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
