import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/statistics_provider.dart';
import '../widgets/skeleton_loader.dart';

class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statisticsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('统计分析', style: AppTextStyles.h1),
          const SizedBox(height: AppConstants.spacingLg),
          if (state.isLoading)
            _buildLoadingState()
          else if (state.error != null)
            _errorWidget(state.error!)
          else ...[
            _buildOverviewCards(state),
            const SizedBox(height: AppConstants.spacingLg),
            _buildChartRow(state),
            const SizedBox(height: AppConstants.spacingLg),
            _buildFairnessSection(state),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        Row(
          children: List.generate(
            3,
            (_) => const Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: SkeletonCard(height: 100),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spacingLg),
        const SkeletonLoader(height: 280),
      ],
    );
  }

  Widget _buildOverviewCards(StatisticsState state) {
    final totalShifts = state.shiftDistribution.values.fold(0, (a, b) => a + b);
    final avgDayScore = state.fairness?.averageDayScore ?? 0.0;
    final avgNightScore = state.fairness?.averageNightScore ?? 0.0;

    return Row(
      children: [
        _StatCard(
          label: '总班次',
          value: totalShifts.toString(),
          icon: Icons.calendar_month_rounded,
          accentColor: AppColors.primary,
        ),
        const SizedBox(width: AppConstants.spacingMd),
        _StatCard(
          label: '日均分',
          value: avgDayScore.toStringAsFixed(1),
          icon: Icons.wb_sunny_rounded,
          accentColor: AppColors.accent,
        ),
        const SizedBox(width: AppConstants.spacingMd),
        _StatCard(
          label: '夜均分',
          value: avgNightScore.toStringAsFixed(1),
          icon: Icons.nightlight_round_rounded,
          accentColor: AppColors.info,
        ),
      ],
    );
  }

  Widget _buildChartRow(StatisticsState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _ChartContainer(
            title: '班次分布',
            child: state.shiftDistribution.isEmpty
                ? _emptyChart()
                : PieChart(
                    PieChartData(
                      sections: _buildPieData(state.shiftDistribution),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: AppConstants.spacingMd),
        Expanded(
          child: _ChartContainer(
            title: '公平性偏差',
            child: state.fairness == null
                ? _emptyChart()
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (state.fairness!.maxDeviation * 1.5)
                          .clamp(1.0, 100.0),
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 1,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.borderLight,
                          strokeWidth: 1,
                        ),
                      ),
                      barGroups: state.fairness!.dayScores.entries
                          .take(10)
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                        final score = entry.value.value;
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: score.clamp(0, 100),
                              color: score > state.fairness!.maxDeviation
                                  ? AppColors.warning
                                  : AppColors.primary,
                              width: 16,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(3),
                                topRight: Radius.circular(3),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildPieData(Map<String, int> distribution) {
    final colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.success,
      AppColors.info,
      AppColors.warning,
      const Color(0xFF9B59B6),
    ];

    return distribution.entries.toList().asMap().entries.map((entry) {
      final color = colors[entry.key % colors.length];
      return PieChartSectionData(
        value: entry.value.value.toDouble(),
        color: color,
        radius: 30,
        titleStyle: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textOnPrimary,
          fontSize: 9,
        ),
        title: '${entry.value.key}\n${entry.value.value}',
      );
    }).toList();
  }

  Widget _buildFairnessSection(StatisticsState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('负荷统计', style: AppTextStyles.h3),
        const SizedBox(height: AppConstants.spacingMd),
        if (state.workload != null)
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildWorkloadRow(
                  '总排班人次',
                  state.workload!.shiftsByPersonnel.values
                      .fold(0, (a, b) => a + b)
                      .toString(),
                ),
                const Divider(height: 1, color: AppColors.border),
                _buildWorkloadRow(
                  '平均每人班次',
                  (state.workload!.shiftsByPersonnel.values.fold(0, (a, b) => a + b) /
                          (state.workload!.shiftsByPersonnel.length.clamp(1, 999)))
                      .toStringAsFixed(1),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildWorkloadRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(
            value,
            style: AppTextStyles.monoLabel.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _emptyChart() {
    return Center(
      child: Text(
        '暂无数据',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
      ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 32),
          const SizedBox(height: AppConstants.spacingSm),
          Text(error,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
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
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Text(
                  label,
                  style: AppTextStyles.monoLabel.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              value,
              style: AppTextStyles.monoData.copyWith(
                fontSize: 24,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartContainer extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartContainer({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.labelLarge),
          const SizedBox(height: AppConstants.spacingMd),
          Expanded(child: child),
        ],
      ),
    );
  }
}
