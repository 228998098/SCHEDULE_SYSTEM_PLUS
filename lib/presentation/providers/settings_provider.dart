import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/scheduling_rules.dart';
import '../../domain/repositories/rules_repository.dart';
import 'init_providers.dart';

class SettingsState {
  final bool isLoading;
  final SchedulingRules rules;
  final bool isSaving;
  final String? error;

  const SettingsState({
    this.isLoading = true,
    required this.rules,
    this.isSaving = false,
    this.error,
  });

  SettingsState copyWith({
    bool? isLoading,
    SchedulingRules? rules,
    bool? isSaving,
    String? error,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      rules: rules ?? this.rules,
      isSaving: isSaving ?? this.isSaving,
      error: error,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final RulesRepository _repo;

  SettingsNotifier(this._repo)
      : super(SettingsState(rules: SchedulingRules())) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final rules = await _repo.get();
      state = state.copyWith(
        isLoading: false,
        rules: rules ?? SchedulingRules(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateRules(SchedulingRules rules) {
    state = state.copyWith(rules: rules);
  }

  Future<void> save() async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final saved = await _repo.save(state.rules);
      state = state.copyWith(isSaving: false, rules: saved);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  Future<void> reset() async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final defaults = await _repo.reset();
      state = state.copyWith(isSaving: false, rules: defaults);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref.watch(rulesRepositoryProvider));
});
