import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/enums.dart';
import '../../domain/services/scheduling_service.dart';
import '../providers/scheduling_provider.dart';
import '../providers/posts_provider.dart';
import '../widgets/schedule_calendar.dart';
import '../widgets/skeleton_loader.dart';

class SchedulingPage extends ConsumerStatefulWidget {
  const SchedulingPage({super.key});

  @override
  ConsumerState<SchedulingPage> createState() => _SchedulingPageState();
}

class _SchedulingPageState extends ConsumerState<SchedulingPage> {
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(schedulingProvider);
    final notifier = ref.read(schedulingProvider.notifier);
    final postsState = ref.watch(postsListProvider);

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('排班管理', style: AppTextStyles.h1),
              const Spacer(),
              if (state.isGenerating)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              _ActionChip(
                  icon: Icons.auto_fix_high_rounded,
                  label: '自动排班',
                  onTap: state.isGenerating
                      ? () {}
                      : () => _onAutoGenerate(notifier, postsState),
                ),
              const SizedBox(width: AppConstants.spacingSm),
              _ActionChip(
                icon: Icons.add_rounded,
                label: '手动添加',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Expanded(
            child: state.isLoading
                ? const SkeletonLoader(height: 400)
                : state.error != null
                    ? _errorWidget(state.error!)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ScheduleCalendar(
                              selectedMonth: state.selectedMonth,
                              schedulesByDate: state.schedulesByDate,
                              postNames: {},
                              onPreviousMonth: notifier.previousMonth,
                              onNextMonth: notifier.nextMonth,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingLg),
                          SizedBox(
                            width: 280,
                            child: _isSchedulesEmpty(state)
                                ? _EmptySchedulePrompt()
                                : _buildDayDetail(state),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _onAutoGenerate(
    SchedulingNotifier notifier,
    PostsListState postsState,
  ) async {
    final posts = postsState.posts;
    if (posts.isEmpty) {
      _showResultSnackBar('没有可用的哨位，请先添加哨位', isError: true);
      return;
    }

    final date = _selectedDay ?? DateTime.now();
    final postIds = posts.where((p) => p.id != null).map((p) => p.id!).toList();

    await notifier.autoGenerate(date: date, postIds: postIds);

    final result = ref.read(schedulingProvider).lastGenerationResult;
    if (result != null) {
      _showResultDialog(result);
    }
  }

  void _showResultDialog(SchedulingResult result) {
    final textStyle = AppTextStyles.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
        title: Row(
          children: [
            Icon(
              result.warnings.isEmpty ? Icons.check_circle : Icons.warning_amber,
              color: result.warnings.isEmpty ? AppColors.success : AppColors.warning,
              size: 24,
            ),
            const SizedBox(width: AppConstants.spacingSm),
            Text('排班完成', style: AppTextStyles.h3),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('生成 ${result.schedules.length} 条排班记录', style: textStyle),
            Text('算法层级: ${result.levelUsed.name}', style: textStyle),
            Text('耗时: ${result.elapsedTime.inMilliseconds}ms', style: textStyle),
            if (result.warnings.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingSm),
              Text('警告:', style: AppTextStyles.labelLarge.copyWith(color: AppColors.warning)),
              ...result.warnings.take(3).map((w) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('· $w', style: AppTextStyles.bodySmall.copyWith(color: AppColors.warning)),
                  )),
              if (result.warnings.length > 3)
                Text('  还有 ${result.warnings.length - 3} 条警告...', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showResultSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildDayDetail(SchedulingState state) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('排班详情', style: AppTextStyles.h3),
              const Spacer(),
              Text(
                '共 ${state.schedules.length} 班次',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Expanded(
            child: state.schedules.isEmpty
                ? Center(
                    child: Text(
                      '选择日期查看排班详情',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  )
                : _buildScheduleList(state),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleList(SchedulingState state) {
    final monthSchedules = state.schedules.take(20).toList();
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: monthSchedules.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: AppConstants.spacingSm),
      itemBuilder: (context, index) {
        final s = monthSchedules[index];
        return _ScheduleMiniCard(schedule: s);
      },
    );
  }

  Widget _errorWidget(String error) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 32),
            const SizedBox(height: AppConstants.spacingSm),
            Text(error,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
          ],
        ),
      ),
    );
  }
}

class _ScheduleMiniCard extends StatelessWidget {
  final Schedule schedule;

  const _ScheduleMiniCard({required this.schedule});

  Color get _statusColor {
    switch (schedule.status) {
      case ShiftStatus.ongoing:
        return AppColors.success;
      case ShiftStatus.completed:
        return AppColors.textHint;
      case ShiftStatus.scheduled:
        return AppColors.primary;
    }
  }

  String get _dateLabel {
    return '${schedule.date.month}/${schedule.date.day}';
  }

  String get _timeLabel {
    final sH = schedule.startTime.hour.toString().padLeft(2, '0');
    final sM = schedule.startTime.minute.toString().padLeft(2, '0');
    final eH = schedule.endTime.hour.toString().padLeft(2, '0');
    final eM = schedule.endTime.minute.toString().padLeft(2, '0');
    return '$sH:$sM-$eH:$eM';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingSm),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 28,
            decoration: BoxDecoration(
              color: _statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppConstants.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _dateLabel,
                  style: AppTextStyles.labelLarge.copyWith(fontSize: 12),
                ),
                Text(
                  '哨位 #${schedule.postId} · $_timeLabel',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textHint,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            schedule.status.label,
            style: AppTextStyles.labelSmall.copyWith(
              color: _statusColor,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

bool _isSchedulesEmpty(SchedulingState state) {
  return state.schedulesByDate.isEmpty ||
      state.schedulesByDate.values.every((list) => list.isEmpty);
}

class _EmptySchedulePrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 36,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            '暂无排班数据',
            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            '请先选择日期并执行排班',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
