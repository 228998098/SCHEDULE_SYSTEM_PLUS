import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/schedule.dart';

class ScheduleCalendar extends StatelessWidget {
  final DateTime selectedMonth;
  final Map<DateTime, List<Schedule>> schedulesByDate;
  final Map<int, String> postNames;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const ScheduleCalendar({
    super.key,
    required this.selectedMonth,
    required this.schedulesByDate,
    required this.postNames,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    final year = selectedMonth.year;
    final month = selectedMonth.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final startWeekday = firstDay.weekday;
    final daysInMonth = lastDay.day;
    final totalCells = startWeekday - 1 + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: [
        _buildMonthHeader(context),
        const SizedBox(height: AppConstants.spacingSm),
        _buildWeekdayLabels(),
        const SizedBox(height: AppConstants.spacingSm),
        ...List.generate(rows, (row) {
          return _buildWeekRow(row, startWeekday, daysInMonth, year, month);
        }),
      ],
    );
  }

  Widget _buildMonthHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 20),
          onPressed: onPreviousMonth,
          style: IconButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
        ),
        Text(
          '${selectedMonth.year}年${selectedMonth.month}月',
          style: AppTextStyles.h3,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right_rounded, size: 20),
          onPressed: onNextMonth,
          style: IconButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildWeekdayLabels() {
    const labels = ['一', '二', '三', '四', '五', '六', '日'];
    return Row(
      children: labels.map((label) {
        return Expanded(
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeekRow(
    int row,
    int startWeekday,
    int daysInMonth,
    int year,
    int month,
  ) {
    final cells = <Widget>[];
    for (int col = 0; col < 7; col++) {
      final dayIndex = row * 7 + col + 1;
      if (dayIndex < startWeekday || dayIndex > startWeekday - 1 + daysInMonth) {
        cells.add(const Expanded(child: SizedBox(height: 80)));
      } else {
        final day = dayIndex - startWeekday + 1;
        final date = DateTime(year, month, day);
        final daySchedules = schedulesByDate[date] ?? [];
        final isToday = _isToday(date);

        cells.add(Expanded(
          child: _buildDayCell(date, day, daySchedules, isToday),
        ));
      }
    }
    return SizedBox(
      height: 88,
      child: Row(children: cells),
    );
  }

  Widget _buildDayCell(
    DateTime date,
    int day,
    List<Schedule> daySchedules,
    bool isToday,
  ) {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isToday ? AppColors.primaryMuted : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(
          color: isToday ? AppColors.primary.withValues(alpha: 0.3) : Colors.transparent,
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            day.toString(),
            style: AppTextStyles.bodySmall.copyWith(
              color: isToday ? AppColors.primary : AppColors.textSecondary,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          if (daySchedules.isNotEmpty)
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: daySchedules.take(2).map((s) {
                  final postName = postNames[s.postId] ?? '#${s.postId}';
                  return Text(
                    postName,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: s.isDayShift
                          ? AppColors.accent.withValues(alpha: 0.7)
                          : AppColors.primary.withValues(alpha: 0.7),
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                }).toList(),
              ),
            ),
          if (daySchedules.length > 2)
            Text(
              '+${daySchedules.length - 2}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textHint,
                fontSize: 8,
              ),
            ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
