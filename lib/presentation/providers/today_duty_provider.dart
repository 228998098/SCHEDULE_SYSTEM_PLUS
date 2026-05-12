import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/repositories/today_duty_repository.dart';
import 'init_providers.dart';

enum TodayDutyViewMode { timeline, personnel }

class TodayDutyState {
  final bool isLoading;
  final DateTime selectedDate;
  final TodayDutyViewMode viewMode;
  final List<Schedule> schedules;
  final List<Personnel> dutyPersonnel;
  final int totalShifts;
  final int filledShifts;
  final int vacantShifts;
  final String? error;

  const TodayDutyState({
    this.isLoading = true,
    required this.selectedDate,
    this.viewMode = TodayDutyViewMode.timeline,
    this.schedules = const [],
    this.dutyPersonnel = const [],
    this.totalShifts = 0,
    this.filledShifts = 0,
    this.vacantShifts = 0,
    this.error,
  });

  TodayDutyState copyWith({
    bool? isLoading,
    DateTime? selectedDate,
    TodayDutyViewMode? viewMode,
    List<Schedule>? schedules,
    List<Personnel>? dutyPersonnel,
    int? totalShifts,
    int? filledShifts,
    int? vacantShifts,
    String? error,
  }) {
    return TodayDutyState(
      isLoading: isLoading ?? this.isLoading,
      selectedDate: selectedDate ?? this.selectedDate,
      viewMode: viewMode ?? this.viewMode,
      schedules: schedules ?? this.schedules,
      dutyPersonnel: dutyPersonnel ?? this.dutyPersonnel,
      totalShifts: totalShifts ?? this.totalShifts,
      filledShifts: filledShifts ?? this.filledShifts,
      vacantShifts: vacantShifts ?? this.vacantShifts,
      error: error,
    );
  }
}

class TodayDutyNotifier extends StateNotifier<TodayDutyState> {
  final TodayDutyRepository _repo;

  TodayDutyNotifier(this._repo)
      : super(TodayDutyState(selectedDate: DateTime.now())) {
    load();
  }

  Future<void> load({DateTime? date}) async {
    final targetDate = date ?? state.selectedDate;
    state = state.copyWith(
      isLoading: true,
      selectedDate: targetDate,
      error: null,
    );
    try {
      final summary = await _repo.getTodaySummary(targetDate);
      state = state.copyWith(
        isLoading: false,
        schedules: summary.schedules,
        dutyPersonnel: summary.dutyPersonnel,
        totalShifts: summary.totalShifts,
        filledShifts: summary.filledShifts,
        vacantShifts: summary.vacantShifts,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setDate(DateTime date) => load(date: date);

  void toggleViewMode() {
    state = state.copyWith(
      viewMode: state.viewMode == TodayDutyViewMode.timeline
          ? TodayDutyViewMode.personnel
          : TodayDutyViewMode.timeline,
    );
  }
}

final todayDutyProvider =
    StateNotifierProvider<TodayDutyNotifier, TodayDutyState>((ref) {
  return TodayDutyNotifier(ref.watch(todayDutyRepositoryProvider));
});
