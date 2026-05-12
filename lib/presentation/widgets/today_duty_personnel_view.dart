import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/enums.dart';

class TodayDutyPersonnelView extends StatelessWidget {
  final List<Personnel> personnel;
  final Map<int, String> postNamesByPersonnel;

  const TodayDutyPersonnelView({
    super.key,
    required this.personnel,
    this.postNamesByPersonnel = const {},
  });

  @override
  Widget build(BuildContext context) {
    if (personnel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_off_rounded,
              size: 48,
              color: AppColors.textHint.withValues(alpha: 0.4),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              '当天暂无值班人员',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: personnel.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: AppConstants.spacingSm),
      itemBuilder: (context, index) {
        final p = personnel[index];
        return _PersonnelCard(personnel: p);
      },
    );
  }
}

class _PersonnelCard extends StatelessWidget {
  final Personnel personnel;

  const _PersonnelCard({required this.personnel});

  Color get _statusColor {
    switch (personnel.status) {
      case PersonnelStatus.active:
        return AppColors.success;
      case PersonnelStatus.vacation:
        return AppColors.info;
      case PersonnelStatus.leave:
        return AppColors.warning;
      case PersonnelStatus.out:
        return AppColors.warning;
      case PersonnelStatus.rotationalRest:
        return Colors.deepPurple;
      case PersonnelStatus.training:
        return AppColors.primary;
      case PersonnelStatus.companyDutyOfficer:
        return Colors.purple;
      case PersonnelStatus.custom:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryMuted,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            alignment: Alignment.center,
            child: Text(
              personnel.name.isNotEmpty ? personnel.name[0] : '?',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.primary,
                fontSize: 18,
              ),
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
                      personnel.name,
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
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusSm),
                      ),
                      child: Text(
                        personnel.customStatusLabel ??
                            personnel.status.label,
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
                  '${personnel.rank} · ${personnel.squad}/${personnel.platoon}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '日 ${personnel.fairnessScoreDay.toStringAsFixed(1)}',
                style: AppTextStyles.monoLabel.copyWith(
                  color: AppColors.accent,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '夜 ${personnel.fairnessScoreNight.toStringAsFixed(1)}',
                style: AppTextStyles.monoLabel.copyWith(
                  color: AppColors.primary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
