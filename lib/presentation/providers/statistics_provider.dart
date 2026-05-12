import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/statistics_repository.dart';
import 'init_providers.dart';

class StatisticsState {
  final bool isLoading;
  final FairnessStats? fairness;
  final WorkloadStats? workload;
  final Map<String, int> shiftDistribution;
  final DateTime startDate;
  final DateTime endDate;
  final String? error;

  const StatisticsState({
    this.isLoading = true,
    this.fairness,
    this.workload,
    this.shiftDistribution = const {},
    required this.startDate,
    required this.endDate,
    this.error,
  });

  StatisticsState copyWith({
    bool? isLoading,
    FairnessStats? fairness,
    WorkloadStats? workload,
    Map<String, int>? shiftDistribution,
    DateTime? startDate,
    DateTime? endDate,
    String? error,
  }) {
    return StatisticsState(
      isLoading: isLoading ?? this.isLoading,
      fairness: fairness ?? this.fairness,
      workload: workload ?? this.workload,
      shiftDistribution: shiftDistribution ?? this.shiftDistribution,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      error: error,
    );
  }
}

class StatisticsNotifier extends StateNotifier<StatisticsState> {
  final StatisticsRepository _repo;

  StatisticsNotifier(this._repo)
      : super(StatisticsState(
          startDate:
              DateTime.now().subtract(const Duration(days: 30)),
          endDate: DateTime.now(),
        )) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final fairness = await _repo.getFairnessStats(
        start: state.startDate,
        end: state.endDate,
      );
      final workload = await _repo.getWorkloadStats(
        start: state.startDate,
        end: state.endDate,
      );
      final distribution = await _repo.getShiftDistribution(
        start: state.startDate,
        end: state.endDate,
      );

      state = state.copyWith(
        isLoading: false,
        fairness: fairness,
        workload: workload,
        shiftDistribution: distribution,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setDateRange(DateTime start, DateTime end) {
    state = state.copyWith(startDate: start, endDate: end);
    load();
  }
}

final statisticsProvider =
    StateNotifierProvider<StatisticsNotifier, StatisticsState>((ref) {
  return StatisticsNotifier(ref.watch(statisticsRepositoryProvider));
});
