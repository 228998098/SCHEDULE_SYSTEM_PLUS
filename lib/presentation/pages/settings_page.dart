import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/settings_provider.dart';
import '../widgets/skeleton_loader.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('系统设置', style: AppTextStyles.h1),
              const Spacer(),
              if (state.isSaving)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          if (state.error != null) ...[
            const SizedBox(height: AppConstants.spacingSm),
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingSm),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: Text(
                state.error!,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingLg),
          if (state.isLoading)
            const SkeletonLoader(height: 400)
          else
            _buildSettingsForm(state, notifier),
        ],
      ),
    );
  }

  Widget _buildSettingsForm(SettingsState state, SettingsNotifier notifier) {
    final rules = state.rules;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection('休息与连续值班'),
        const SizedBox(height: AppConstants.spacingSm),
        _buildCard([
          _SliderSetting(
            label: '最小休息时间（小时）',
            value: rules.minRestHours.toDouble(),
            min: 4,
            max: 24,
            divisions: 20,
            displayValue: '${rules.minRestHours} 小时',
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(minRestHours: v.round()),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _SwitchSetting(
            label: '避免连续值班',
            subtitle: '同一人员不在连续时段重复排班',
            value: rules.avoidConsecutiveShifts,
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(avoidConsecutiveShifts: v),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _SwitchSetting(
            label: '避免跨夜立即轮班',
            subtitle: '夜班结束后次日上午不安排值班',
            value: rules.avoidOvernightToMorning,
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(avoidOvernightToMorning: v),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _SwitchSetting(
            label: '避免次日同哨位',
            subtitle: '同一人员次日不安排同一哨位',
            value: rules.avoidSameShiftNextDay,
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(avoidSameShiftNextDay: v),
              );
            },
          ),
        ]),

        const SizedBox(height: AppConstants.spacingLg),
        _buildSection('公平性参数'),
        const SizedBox(height: AppConstants.spacingSm),
        _buildCard([
          _SliderSetting(
            label: '公平性权重',
            value: rules.fairnessWeight,
            min: 0,
            max: 5,
            divisions: 50,
            displayValue: rules.fairnessWeight.toStringAsFixed(1),
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(fairnessWeight: v),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _SliderSetting(
            label: '公平性窗口（天）',
            value: rules.fairnessWindowDays.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            displayValue: '${rules.fairnessWindowDays} 天',
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(fairnessWindowDays: v.round()),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _SwitchSetting(
            label: '昼夜分数分开统计',
            subtitle: '日班和夜班公平性指标独立计算',
            value: rules.separateDayNightScores,
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(separateDayNightScores: v),
              );
            },
          ),
        ]),

        const SizedBox(height: AppConstants.spacingLg),
        _buildSection('班次权重'),
        const SizedBox(height: AppConstants.spacingSm),
        _buildCard([
          _SliderSetting(
            label: '午餐班权重',
            value: rules.lunchBreakWeight,
            min: 0.5,
            max: 5,
            divisions: 45,
            displayValue: rules.lunchBreakWeight.toStringAsFixed(1),
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(lunchBreakWeight: v),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _SliderSetting(
            label: '夜班权重',
            value: rules.nightShiftWeight,
            min: 0.5,
            max: 5,
            divisions: 45,
            displayValue: rules.nightShiftWeight.toStringAsFixed(1),
            onChanged: (v) {
              notifier.updateRules(
                rules.copyWith(nightShiftWeight: v),
              );
            },
          ),
        ]),

        const SizedBox(height: AppConstants.spacingXl),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: state.isSaving ? null : notifier.reset,
                child: const Text('恢复默认'),
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: ElevatedButton(
                onPressed: state.isSaving ? null : notifier.save,
                child: const Text('保存设置'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMd),
        Center(
          child: Text(
            '最后更新：${_formatDateTime(rules.updatedAt)}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textHint,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _SliderSetting extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String displayValue;
  final ValueChanged<double> onChanged;

  const _SliderSetting({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.displayValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.bodyMedium),
              Text(
                displayValue,
                style: AppTextStyles.monoLabel.copyWith(
                  color: AppColors.primary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXs),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SwitchSetting extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchSetting({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label, style: AppTextStyles.bodyMedium),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
      ),
      value: value,
      activeThumbColor: AppColors.primary,
      onChanged: onChanged,
    );
  }
}
