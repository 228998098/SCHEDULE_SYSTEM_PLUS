import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/data/services/scheduling_service_impl.dart';
import 'package:schedule_system_plus/domain/entities/conflict_result.dart';
import 'package:schedule_system_plus/domain/entities/enums.dart';
import 'package:schedule_system_plus/domain/entities/personnel.dart';
import 'package:schedule_system_plus/domain/entities/post.dart';
import 'package:schedule_system_plus/domain/entities/schedule.dart';
import 'package:schedule_system_plus/domain/entities/scheduling_rules.dart';
import 'package:schedule_system_plus/domain/repositories/personnel_repository.dart';
import 'package:schedule_system_plus/domain/repositories/post_repository.dart';
import 'package:schedule_system_plus/domain/repositories/rules_repository.dart';
import 'package:schedule_system_plus/domain/repositories/schedule_repository.dart';
import 'package:schedule_system_plus/domain/services/conflict_detector.dart';

final _today = DateTime(2026, 5, 10);

Personnel _makeActivePerson(int id, {String rank = '列兵', String name = '测试'}) {
  return Personnel(
    id: id,
    name: '$name$id',
    rank: rank,
    squad: '1中队',
    platoon: '1排',
    status: PersonnelStatus.active,
  );
}

Schedule _makeSchedule({
  required int id,
  required int postId,
  required List<int> personnelIds,
  required bool isDayShift,
}) {
  return Schedule(
    id: id,
    date: _today,
    startTime: DateTime(2026, 5, 10, 8, 0),
    endTime: DateTime(2026, 5, 10, 12, 0),
    postId: postId,
    personnelIds: personnelIds,
    isDayShift: isDayShift,
    scoreValue: 1.0,
  );
}

class _FakePersonnelRepo implements PersonnelRepository {
  final List<Personnel> activePersonnel;

  _FakePersonnelRepo(this.activePersonnel);

  @override
  Future<List<Personnel>> getActive() async => activePersonnel;

  @override
  Future<List<Personnel>> getAll({String? squad, String? platoon, String? query}) async => activePersonnel;
  @override
  Future<Personnel?> getById(int id) async => null;
  @override
  Future<Personnel> create(Personnel p) async => p;
  @override
  Future<Personnel> update(Personnel p) async => p;
  @override
  Future<void> delete(int id) async {}
  @override
  Future<List<Personnel>> getAvailable({required DateTime date, required DateTime startTime, required DateTime endTime}) async => activePersonnel;
}

class _FakePostRepo implements PostRepository {
  final Post? post;

  _FakePostRepo(this.post);

  @override
  Future<Post?> getById(int id) async => post;
  @override
  Future<List<Post>> getAll() async => post != null ? [post!] : [];
  @override
  Future<Post> create(Post p) async => p;
  @override
  Future<Post> update(Post p) async => p;
  @override
  Future<void> delete(int id) async {}
  @override
  Future<List<Post>> getRequired() async => [];
  @override
  Future<List<String>> getAllPositionNames() async => [];
}

class _FakeScheduleRepo implements ScheduleRepository {
  final Schedule? schedule;
  final List<Schedule> recentSchedules;

  _FakeScheduleRepo({this.schedule, this.recentSchedules = const []});

  @override
  Future<Schedule?> getById(int id) async => schedule;
  @override
  Future<List<Schedule>> getByDateRange(DateTime start, DateTime end) async => recentSchedules;
  @override
  Future<List<Schedule>> getByDate(DateTime date) async => [];
  @override
  Future<List<Schedule>> getByPostId(int postId, DateTime date) async => [];
  @override
  Future<Schedule> create(Schedule s) async => s;
  @override
  Future<List<Schedule>> createBatch(List<Schedule> schedules) async => schedules;
  @override
  Future<Schedule> update(Schedule s) async => s;
  @override
  Future<void> delete(int id) async {}
  @override
  Future<void> deleteByDate(DateTime date) async {}
  @override
  Future<List<Schedule>> getByPersonnelId(int personnelId, DateTime start, DateTime end) async => [];
}

class _FakeRulesRepo implements RulesRepository {
  final SchedulingRules rules;

  _FakeRulesRepo(this.rules);

  @override
  Future<SchedulingRules?> get() async => rules;
  @override
  Future<SchedulingRules> save(SchedulingRules rules) async => rules;
  @override
  Future<SchedulingRules> reset() async => rules;
}

class _FakeConflictDetector implements ConflictDetector {
  @override
  Future<void> preloadDaySchedules(DateTime date, List<int> personnelIds) async {}
  @override
  void addDaySchedule(Schedule schedule) {}
  @override
  void clearDayCache(DateTime date) {}
  @override
  void clearAllCache() {}
  @override
  Future<bool> hasUnavailableTimeConflict(Personnel person, DateTime scheduleStart, DateTime scheduleEnd) async => false;
  @override
  Future<bool> exceedsMaxShiftsPerDay(Personnel person, DateTime date, SchedulingRules rules) async => false;
  @override
  Future<bool> hasInsufficientRest(Personnel person, DateTime scheduleStart, SchedulingRules rules) async => false;
  @override
  bool meetsRankRequirement(Personnel person, Post post, {int? positionIndex}) => true;
  @override
  bool meetsDutyRoleRequirement(Personnel person, Position position) => true;
  @override
  Future<ConflictResult> detectAll({required Personnel person, required Post post, required DateTime scheduleStart, required DateTime scheduleEnd, required DateTime date, required SchedulingRules rules}) async => ConflictResult.noConflict();
  @override
  bool hasConsecutiveShiftConflict({required int personnelId, required DateTime startTime, required DateTime endTime, required Map<int, List<ShiftSlotInfo>> assignedPersonnel}) => false;
  @override
  bool hasSameShiftYesterday({required int personnelId, required int postId, required DateTime date, required List<Schedule> recentSchedules}) => false;
  @override
  bool hasOvernightToMorningConflict({required int personnelId, required DateTime scheduleStart, required List<Schedule> recentSchedules}) => false;
}

SchedulingServiceImpl _createService({
  required List<Personnel> activePersonnel,
  Post? post,
  Schedule? schedule,
  List<Schedule> recentSchedules = const [],
  SchedulingRules? rules,
}) {
  return SchedulingServiceImpl(
    personnelRepo: _FakePersonnelRepo(activePersonnel),
    postRepo: _FakePostRepo(post),
    scheduleRepo: _FakeScheduleRepo(schedule: schedule, recentSchedules: recentSchedules),
    rulesRepo: _FakeRulesRepo(rules ?? SchedulingRules()),
    conflictDetector: _FakeConflictDetector(),
  );
}

void main() {
  group('recommendSubstitutes', () {
    test('returns empty when schedule not found', () async {
      final service = _createService(
        activePersonnel: [_makeActivePerson(1)],
      );
      final result = await service.recommendSubstitutes(
        scheduleId: 999,
        replacedPersonnelId: 1,
      );
      expect(result, isEmpty);
    });

    test('excludes replaced person from candidates', () async {
      final activePersonnel = [
        _makeActivePerson(1, name: '被替换'),
        _makeActivePerson(2, name: '候选'),
      ];
      final schedule = _makeSchedule(id: 1, postId: 1, personnelIds: [1], isDayShift: true);

      final service = _createService(
        activePersonnel: activePersonnel,
        post: Post(id: 1, name: '哨位A'),
        schedule: schedule,
      );

      final result = await service.recommendSubstitutes(
        scheduleId: 1,
        replacedPersonnelId: 1,
      );

      expect(result.length, 1);
      expect(result.first.id, 2);
    });

    test('returns at most 5 substitutes', () async {
      final activePersonnel = List.generate(
        10,
        (i) => _makeActivePerson(i + 1, name: '候选'),
      );
      final schedule = _makeSchedule(id: 1, postId: 1, personnelIds: [100], isDayShift: true);

      final service = _createService(
        activePersonnel: activePersonnel,
        post: Post(id: 1, name: '哨位A'),
        schedule: schedule,
      );

      final result = await service.recommendSubstitutes(
        scheduleId: 1,
        replacedPersonnelId: 100,
      );

      expect(result.length, lessThanOrEqualTo(5));
    });

    test('excludes personnel already on the schedule', () async {
      final activePersonnel = [
        _makeActivePerson(1, name: '已在'),
        _makeActivePerson(2, name: '候选'),
      ];
      final schedule = _makeSchedule(id: 1, postId: 1, personnelIds: [100, 1], isDayShift: true);

      final service = _createService(
        activePersonnel: activePersonnel,
        post: Post(id: 1, name: '哨位A'),
        schedule: schedule,
      );

      final result = await service.recommendSubstitutes(
        scheduleId: 1,
        replacedPersonnelId: 100,
      );

      expect(result.length, 1);
      expect(result.first.id, 2);
    });

    test('sorts by fairness score ascending (lower=less recently worked)', () async {
      final activePersonnel = List.generate(
        3,
        (i) => _makeActivePerson(i + 1, name: '候选'),
      );

      final schedule = _makeSchedule(id: 1, postId: 1, personnelIds: [100], isDayShift: true);

      final recentSchedules = [
        Schedule(
          id: 10,
          date: _today,
          startTime: DateTime(2026, 5, 10, 14, 0),
          endTime: DateTime(2026, 5, 10, 18, 0),
          postId: 2,
          personnelIds: [2],
          isDayShift: true,
          scoreValue: 5.0,
        ),
      ];

      final service = _createService(
        activePersonnel: activePersonnel,
        post: Post(id: 1, name: '哨位A'),
        schedule: schedule,
        recentSchedules: recentSchedules,
      );

      final result = await service.recommendSubstitutes(
        scheduleId: 1,
        replacedPersonnelId: 100,
      );

      expect(result.isNotEmpty, isTrue);
      expect(result.first.id, isNot(2));
    });

    test('respects maxConsecutiveDays', () async {
      final activePersonnel = [
        _makeActivePerson(1, name: '候选1'),
        _makeActivePerson(2, name: '超限'),
      ];

      final schedule = _makeSchedule(id: 1, postId: 1, personnelIds: [100], isDayShift: true);

      final recentSchedules = List.generate(
        3,
        (i) => Schedule(
          id: 10 + i,
          date: _today.subtract(Duration(days: i + 1)),
          startTime: DateTime(2026, 5, 10, 8, 0),
          endTime: DateTime(2026, 5, 10, 12, 0),
          postId: 1,
          personnelIds: [2],
          isDayShift: true,
          scoreValue: 1.0,
        ),
      );

      final service = _createService(
        activePersonnel: activePersonnel,
        post: Post(id: 1, name: '哨位A'),
        schedule: schedule,
        recentSchedules: recentSchedules,
        rules: SchedulingRules(maxConsecutiveDays: 3),
      );

      final result = await service.recommendSubstitutes(
        scheduleId: 1,
        replacedPersonnelId: 100,
      );

      expect(result.any((p) => p.id == 2), isFalse);
      expect(result.any((p) => p.id == 1), isTrue);
    });
  });

  group('getConsecutiveDaysMap', () {
    test('returns 0 for personnel with no schedules', () async {
      final activePersonnel = [_makeActivePerson(1)];

      final service = _createService(activePersonnel: activePersonnel);

      final result = await service.getConsecutiveDaysMap(date: _today);
      expect(result[1], 0);
    });

    test('counts consecutive days correctly', () async {
      final activePersonnel = [_makeActivePerson(1)];

      final recentSchedules = [
        Schedule(
          id: 1,
          date: _today.subtract(const Duration(days: 1)),
          startTime: DateTime(2026, 5, 9, 8, 0),
          endTime: DateTime(2026, 5, 9, 12, 0),
          postId: 1,
          personnelIds: [1],
          isDayShift: true,
          scoreValue: 1.0,
        ),
        Schedule(
          id: 2,
          date: _today.subtract(const Duration(days: 2)),
          startTime: DateTime(2026, 5, 8, 8, 0),
          endTime: DateTime(2026, 5, 8, 12, 0),
          postId: 1,
          personnelIds: [1],
          isDayShift: true,
          scoreValue: 1.0,
        ),
      ];

      final service = _createService(
        activePersonnel: activePersonnel,
        recentSchedules: recentSchedules,
      );

      final result = await service.getConsecutiveDaysMap(date: _today);
      expect(result[1], 2);
    });

    test('resets count after a gap day', () async {
      final activePersonnel = [_makeActivePerson(1)];

      final recentSchedules = [
        Schedule(
          id: 1,
          date: _today.subtract(const Duration(days: 2)),
          startTime: DateTime(2026, 5, 8, 8, 0),
          endTime: DateTime(2026, 5, 8, 12, 0),
          postId: 1,
          personnelIds: [1],
          isDayShift: true,
          scoreValue: 1.0,
        ),
      ];

      final service = _createService(
        activePersonnel: activePersonnel,
        recentSchedules: recentSchedules,
      );

      final result = await service.getConsecutiveDaysMap(date: _today);
      expect(result[1], 0);
    });
  });
}
