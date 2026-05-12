import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/personnel.dart';

class TodayDutyBanner extends StatelessWidget {
  final DateTime date;
  final int totalShifts;
  final int filledShifts;
  final int vacantShifts;
  final List<Personnel> dutyPersonnel;

  const TodayDutyBanner({
    super.key,
    required this.date,
    required this.totalShifts,
    required this.filledShifts,
    required this.vacantShifts,
    this.dutyPersonnel = const [],
  });

  @override
  Widget build(BuildContext context) {
    final hasVacant = vacantShifts > 0;
    final statusColor = hasVacant ? AppColors.warning : AppColors.success;
    final statusText = hasVacant ? '$vacantShifts 空缺' : '全部就位';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surface,
            hasVacant
                ? AppColors.warning.withValues(alpha: 0.05)
                : AppColors.success.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                      style: AppTextStyles.h2,
                    ),
                    const SizedBox(width: AppConstants.spacingSm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingSm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusSm),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusText,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingSm),
                Text(
                  '${_weekdayName(date.weekday)} · $filledShifts/$totalShifts 班次已填满',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (dutyPersonnel.isNotEmpty)
            SizedBox(
              height: 36,
              child: _buildPersonnelAvatars(),
            ),
        ],
      ),
    );
  }

  Widget _buildPersonnelAvatars() {
    final displayList = dutyPersonnel.take(5).toList();
    final overflow = dutyPersonnel.length - 5;

    return Row(
      children: [
        ...List.generate(displayList.length, (index) {
          final p = displayList[index];
          final initial = p.name.isNotEmpty ? p.name[0] : '?';
          final colors = [
            AppColors.primary,
            AppColors.accent,
            AppColors.success,
            AppColors.info,
            const Color(0xFF9B59B6),
          ];
          return Transform.translate(
            offset: Offset(-4.0 * index, 0),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colors[index % colors.length].withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors[index % colors.length].withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors[index % colors.length],
                  fontSize: 12,
                ),
              ),
            ),
          );
        }),
        if (overflow > 0)
          Transform.translate(
            offset: Offset(-4.0 * displayList.length, 0),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: Text(
                '+$overflow',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _weekdayName(int weekday) {
    const names = ['一', '二', '三', '四', '五', '六', '日'];
    return '星期${names[weekday - 1]}';
  }
}
