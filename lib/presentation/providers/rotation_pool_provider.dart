import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/rotation_pool.dart';
import '../../domain/repositories/rotation_pool_repository.dart';
import 'init_providers.dart';

class RotationPoolListState {
  final bool isLoading;
  final List<RotationPool> pools;
  final String? error;

  const RotationPoolListState({
    this.isLoading = true,
    this.pools = const [],
    this.error,
  });

  RotationPoolListState copyWith({
    bool? isLoading,
    List<RotationPool>? pools,
    String? error,
  }) {
    return RotationPoolListState(
      isLoading: isLoading ?? this.isLoading,
      pools: pools ?? this.pools,
      error: error,
    );
  }
}

class RotationPoolListNotifier extends StateNotifier<RotationPoolListState> {
  final RotationPoolRepository _repo;

  RotationPoolListNotifier(this._repo) : super(const RotationPoolListState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final pools = await _repo.getAll();
      state = state.copyWith(isLoading: false, pools: pools);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> create(RotationPool pool) async {
    await _repo.create(pool);
    await load();
  }

  Future<void> update(RotationPool pool) async {
    await _repo.update(pool);
    await load();
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await load();
  }
}

final rotationPoolListProvider =
    StateNotifierProvider<RotationPoolListNotifier, RotationPoolListState>((ref) {
  return RotationPoolListNotifier(ref.watch(rotationPoolRepositoryProvider));
});
