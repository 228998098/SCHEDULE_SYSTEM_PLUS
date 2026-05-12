import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/services/scheduling_service.dart';
import 'init_providers.dart';

class SchedulingState {
  final bool isLoading;
  final bool isGenerating;
  final DateTime selectedMonth;
  final List<Schedule> schedules;
  final Map<DateTime, List<Schedule>> schedulesByDate;
  final SchedulingResult? lastGenerationResult;
  final String? error;

  const SchedulingState({
    this.isLoading = true,
    this.isGenerating = false,
    required this.selectedMonth,
    this.schedules = const [],
    this.schedulesByDate = const {},
    this.lastGenerationResult,
    this.error,
  });

  SchedulingState copyWith({
    bool? isLoading,
    bool? isGenerating,
    DateTime? selectedMonth,
    List<Schedule>? schedules,
    Map<DateTime, List<Schedule>>? schedulesByDate,
    SchedulingResult? lastGenerationResult,
    String? error,
  }) {
    return SchedulingState(
      isLoading: isLoading ?? this.isLoading,
      isGenerating: isGenerating ?? this.isGenerating,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      schedules: schedules ?? this.schedules,
      schedulesByDate: schedulesByDate ?? this.schedulesByDate,
      lastGenerationResult:
          lastGenerationResult ?? this.lastGenerationResult,
      error: error,
    );
  }
}

class SchedulingNotifier extends StateNotifier<SchedulingState> {
  final ScheduleRepository _repo;
  final SchedulingService _schedulingService;

  SchedulingNotifier(this._repo, this._schedulingService)
      : super(SchedulingState(
          selectedMonth: DateTime(DateTime.now().year, DateTime.now().month),
        )) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final year = state.selectedMonth.year;
      final month = state.selectedMonth.month;
      final firstDay = DateTime(year, month, 1);
      final lastDay = DateTime(year, month + 1, 0);
      final schedules = await _repo.getByDateRange(firstDay, lastDay);

      final byDate = <DateTime, List<Schedule>>{};
      for (final s in schedules) {
        final key = DateTime(s.date.year, s.date.month, s.date.day);
        byDate.putIfAbsent(key, () => []).add(s);
      }

      state = state.copyWith(
        isLoading: false,
        schedules: schedules,
        schedulesByDate: byDate,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void previousMonth() {
    state = state.copyWith(
      selectedMonth: DateTime(
        state.selectedMonth.year,
        state.selectedMonth.month - 1,
      ),
    );
    load();
  }

  void nextMonth() {
    state = state.copyWith(
      selectedMonth: DateTime(
        state.selectedMonth.year,
        state.selectedMonth.month + 1,
      ),
    );
    load();
  }

  void goToMonth(DateTime date) {
    state = state.copyWith(
      selectedMonth: DateTime(date.year, date.month),
    );
    load();
  }

  Future<void> autoGenerate({
    required DateTime date,
    required List<int> postIds,
    SchedulingRulesOverrides? overrides,
  }) async {
    state = state.copyWith(isGenerating: true, error: null);
    try {
      final result = await _schedulingService.generateSchedule(
        date: date,
        postIds: postIds,
        overrides: overrides,
      );

      if (result.schedules.isNotEmpty) {
        await _repo.deleteByDate(date);
        await _repo.createBatch(result.schedules);
      }

      state = state.copyWith(
        isGenerating: false,
        lastGenerationResult: result,
      );
      await load();
    } catch (e) {
      state = state.copyWith(isGenerating: false, error: e.toString());
    }
  }

  Future<void> deleteSchedule(int id) async {
    try {
      await _repo.delete(id);
      await load();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final schedulingProvider =
    StateNotifierProvider<SchedulingNotifier, SchedulingState>((ref) {
  return SchedulingNotifier(
    ref.watch(scheduleRepositoryProvider),
    ref.watch(schedulingServiceProvider),
  );
});
