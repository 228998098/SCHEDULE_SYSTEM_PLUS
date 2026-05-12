import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/personnel_repository.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/entities/enums.dart';
import '../../domain/repositories/today_duty_repository.dart';
import 'init_providers.dart';

class DashboardMetrics {
  final int totalPersonnel;
  final int activePersonnel;
  final int totalPosts;
  final int requiredPosts;
  final int todayShifts;
  final int filledShifts;
  final int vacantShifts;

  const DashboardMetrics({
    this.totalPersonnel = 0,
    this.activePersonnel = 0,
    this.totalPosts = 0,
    this.requiredPosts = 0,
    this.todayShifts = 0,
    this.filledShifts = 0,
    this.vacantShifts = 0,
  });
}

class DashboardState {
  final bool isLoading;
  final DashboardMetrics metrics;
  final String? error;

  const DashboardState({
    this.isLoading = true,
    this.metrics = const DashboardMetrics(),
    this.error,
  });

  DashboardState copyWith({
    bool? isLoading,
    DashboardMetrics? metrics,
    String? error,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      metrics: metrics ?? this.metrics,
      error: error,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final PersonnelRepository _personnelRepo;
  final PostRepository _postRepo;
  final TodayDutyRepository _todayDutyRepo;

  DashboardNotifier(this._personnelRepo, this._postRepo, this._todayDutyRepo)
      : super(const DashboardState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final personnel = await _personnelRepo.getAll();
      final posts = await _postRepo.getAll();
      final todaySummary =
          await _todayDutyRepo.getTodaySummary(DateTime.now());

      final activeCount = personnel
          .where((p) => p.status == PersonnelStatus.active)
          .length;

      state = state.copyWith(
        isLoading: false,
        metrics: DashboardMetrics(
          totalPersonnel: personnel.length,
          activePersonnel: activeCount,
          totalPosts: posts.length,
          requiredPosts: posts.where((p) => p.isRequired).length,
          todayShifts: todaySummary.totalShifts,
          filledShifts: todaySummary.filledShifts,
          vacantShifts: todaySummary.vacantShifts,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(
    ref.watch(personnelRepositoryProvider),
    ref.watch(postRepositoryProvider),
    ref.watch(todayDutyRepositoryProvider),
  );
});
