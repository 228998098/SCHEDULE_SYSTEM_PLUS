import '../entities/scheduling_rules.dart';

abstract class RulesRepository {
  Future<SchedulingRules?> get();

  Future<SchedulingRules> save(SchedulingRules rules);

  Future<SchedulingRules> reset();
}