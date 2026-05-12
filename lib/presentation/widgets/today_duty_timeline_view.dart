import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/enums.dart';

class TodayDutyTimelineView extends StatelessWidget {
  final List<Schedule> schedules;
  final Map<int, String> postNames;
  final Map<int, String> personnelNames;

  const TodayDutyTimelineView({
    super.key,
    required this.schedules,
    this.postNames = const {},
    this.personnelNames = const {},
  });

  @override
  Widget build(BuildContext context) {
    if (schedules.isEmpty) {
      return _buildEmptyState();
    }

    final sorted = List<Schedule>.from(schedules)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: sorted.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: AppConstants.spacingSm),
      itemBuilder: (context, index) {
        final s = sorted[index];
        final postName = postNames[s.postId] ?? '哨位 #${s.postId}';
        final names = s.personnelIds
            .map((id) => personnelNames[id] ?? '人员 #$id')
            .toList();

        return _TimelineItem(
          schedule: s,
          postName: postName,
          personnelNames: names,
          isFirst: index == 0,
          isLast: index == sorted.length - 1,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.4),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            '当天暂无排班',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final Schedule schedule;
  final String postName;
  final List<String> personnelNames;
  final bool isFirst;
  final bool isLast;

  const _TimelineItem({
    required this.schedule,
    required this.postName,
    this.personnelNames = const [],
    this.isFirst = false,
    this.isLast = false,
  });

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

  String get _timeLabel {
    final sH = schedule.startTime.hour.toString().padLeft(2, '0');
    final sM = schedule.startTime.minute.toString().padLeft(2, '0');
    final eH = schedule.endTime.hour.toString().padLeft(2, '0');
    final eM = schedule.endTime.minute.toString().padLeft(2, '0');
    return '$sH:$sM - $eH:$eM';
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                if (!isFirst)
                  Container(
                    width: 2,
                    height: AppConstants.spacingSm + 4,
                    color: AppColors.border,
                  ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _statusColor.withValues(alpha: 0.3),
                      width: 3,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(
                bottom: isLast ? 0 : AppConstants.spacingSm,
              ),
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          postName,
                          style: AppTextStyles.labelLarge,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingSm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSm,
                          ),
                        ),
                        child: Text(
                          schedule.status.label,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: _statusColor,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingXs),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _timeLabel,
                        style: AppTextStyles.monoLabel.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      Icon(
                        schedule.isDayShift
                            ? Icons.wb_sunny_rounded
                            : Icons.nightlight_round_rounded,
                        size: 14,
                        color: AppColors.textHint,
                      ),
                    ],
                  ),
                  if (personnelNames.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spacingXs),
                    Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: personnelNames.map((name) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryMuted,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSm,
                            ),
                          ),
                          child: Text(
                            name,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
