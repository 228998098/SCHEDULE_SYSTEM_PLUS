import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/enums.dart';
import '../../domain/repositories/personnel_repository.dart';
import 'init_providers.dart';

class PersonnelListState {
  final bool isLoading;
  final List<Personnel> personnel;
  final String searchQuery;
  final String? filterSquad;
  final String? filterPlatoon;
  final PersonnelStatus? filterStatus;
  final String? filterRank;
  final String? error;

  const PersonnelListState({
    this.isLoading = true,
    this.personnel = const [],
    this.searchQuery = '',
    this.filterSquad,
    this.filterPlatoon,
    this.filterStatus,
    this.filterRank,
    this.error,
  });

  PersonnelListState copyWith({
    bool? isLoading,
    List<Personnel>? personnel,
    String? searchQuery,
    String? filterSquad,
    String? filterPlatoon,
    PersonnelStatus? filterStatus,
    String? filterRank,
    String? error,
  }) {
    return PersonnelListState(
      isLoading: isLoading ?? this.isLoading,
      personnel: personnel ?? this.personnel,
      searchQuery: searchQuery ?? this.searchQuery,
      filterSquad: filterSquad ?? this.filterSquad,
      filterPlatoon: filterPlatoon ?? this.filterPlatoon,
      filterStatus: filterStatus ?? this.filterStatus,
      filterRank: filterRank ?? this.filterRank,
      error: error,
    );
  }
}

class PersonnelListNotifier extends StateNotifier<PersonnelListState> {
  final PersonnelRepository _repo;

  PersonnelListNotifier(this._repo) : super(const PersonnelListState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final personnel = await _repo.getAll(
        squad: state.filterSquad,
        platoon: state.filterPlatoon,
        query: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      var filtered = personnel;
      if (state.filterStatus != null) {
        filtered = filtered
            .where((p) => p.status == state.filterStatus)
            .toList();
      }
      if (state.filterRank != null && state.filterRank!.isNotEmpty) {
        filtered = filtered
            .where((p) => p.rank == state.filterRank)
            .toList();
      }

      state = state.copyWith(isLoading: false, personnel: filtered);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
    load();
  }

  void setSquadFilter(String? squad) {
    state = state.copyWith(filterSquad: squad);
    load();
  }

  void setPlatoonFilter(String? platoon) {
    state = state.copyWith(filterPlatoon: platoon);
    load();
  }

  void setStatusFilter(PersonnelStatus? status) {
    state = state.copyWith(filterStatus: status);
    load();
  }

  void setRankFilter(String? rank) {
    state = state.copyWith(filterRank: rank);
    load();
  }

  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      filterSquad: null,
      filterPlatoon: null,
      filterStatus: null,
      filterRank: null,
    );
    load();
  }

  Future<void> create(Personnel personnel) async {
    await _repo.create(personnel);
    await load();
  }

  Future<void> update(Personnel personnel) async {
    await _repo.update(personnel);
    await load();
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> batchUpdateStatus(List<int> ids, PersonnelStatus status) async {
    for (final id in ids) {
      final currentList = state.personnel;
      final index = currentList.indexWhere((p) => p.id == id);
      if (index == -1) continue;
      final updated = currentList[index].copyWith(status: status);
      await _repo.update(updated);
    }
    await load();
  }

  Future<void> batchUpdateRank(List<int> ids, String rank) async {
    for (final id in ids) {
      final currentList = state.personnel;
      final index = currentList.indexWhere((p) => p.id == id);
      if (index == -1) continue;
      final updated = currentList[index].copyWith(rank: rank);
      await _repo.update(updated);
    }
    await load();
  }

  Future<void> batchDelete(List<int> ids) async {
    for (final id in ids) {
      await _repo.delete(id);
    }
    await load();
  }

  List<String> get availableSquads {
    final squads = <String>{};
    for (final p in state.personnel) {
      squads.add(p.squad);
    }
    return squads.toList()..sort();
  }

  List<String> get availablePlatoons {
    final platoons = <String>{};
    for (final p in state.personnel) {
      platoons.add(p.platoon);
    }
    return platoons.toList()..sort();
  }
}

final personnelListProvider =
    StateNotifierProvider<PersonnelListNotifier, PersonnelListState>((ref) {
  return PersonnelListNotifier(ref.watch(personnelRepositoryProvider));
});
