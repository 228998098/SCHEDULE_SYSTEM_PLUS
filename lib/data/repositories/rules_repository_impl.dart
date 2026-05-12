import '../../domain/entities/scheduling_rules.dart';
import '../../domain/repositories/rules_repository.dart';
import '../datasources/database_helper.dart';
import '../models/rules_model.dart';

class RulesRepositoryImpl implements RulesRepository {
  final DatabaseHelper _db;

  RulesRepositoryImpl(this._db);

  @override
  Future<SchedulingRules?> get() async {
    final row = await _db.querySingle('scheduling_rules');
    if (row == null) return null;
    return RulesModel.fromMap(row);
  }

  @override
  Future<SchedulingRules> save(SchedulingRules rules) async {
    final map = RulesModel.toMap(rules);
    map['updated_at'] = DateTime.now().toIso8601String();

    final existing = await get();
    if (existing?.id != null) {
      await _db.update('scheduling_rules', map, 'id = ?', [existing!.id]);
      return rules.copyWith(id: existing.id);
    } else {
      final id = await _db.insert('scheduling_rules', map);
      return rules.copyWith(id: id);
    }
  }

  @override
  Future<SchedulingRules> reset() async {
    final defaults = SchedulingRules();
    final map = RulesModel.toMap(defaults);
    map['updated_at'] = DateTime.now().toIso8601String();

    final existing = await get();
    if (existing?.id != null) {
      await _db.update('scheduling_rules', map, 'id = ?', [existing!.id]);
    } else {
      await _db.insert('scheduling_rules', map);
    }

    return defaults;
  }
}