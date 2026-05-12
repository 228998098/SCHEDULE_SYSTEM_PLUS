import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/enums.dart';

class ShiftCard extends StatelessWidget {
  final Schedule schedule;
  final String postName;
  final List<String> personnelNames;
  final VoidCallback? onTap;

  const ShiftCard({
    super.key,
    required this.schedule,
    required this.postName,
    this.personnelNames = const [],
    this.onTap,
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

  String get _timeRange {
    final startHour = schedule.startTime.hour.toString().padLeft(2, '0');
    final startMin = schedule.startTime.minute.toString().padLeft(2, '0');
    final endHour = schedule.endTime.hour.toString().padLeft(2, '0');
    final endMin = schedule.endTime.minute.toString().padLeft(2, '0');
    return '$startHour:$startMin — $endHour:$endMin';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.spacingMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: _statusColor,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusSm),
                ),
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          postName,
                          style: AppTextStyles.labelLarge,
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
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
                    Text(
                      _timeRange,
                      style: AppTextStyles.monoLabel.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (personnelNames.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.spacingXs),
                      Text(
                        personnelNames.join('、'),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (schedule.isDayShift)
                Icon(
                  Icons.wb_sunny_rounded,
                  size: 16,
                  color: AppColors.accent.withValues(alpha: 0.6),
                )
              else
                Icon(
                  Icons.nightlight_round_rounded,
                  size: 16,
                  color: AppColors.primary.withValues(alpha: 0.6),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
