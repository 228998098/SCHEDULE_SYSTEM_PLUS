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

Personnel _makePerson(int id, {required String rank, List<String> dutyRoles = const []}) {
  return Personnel(id: id, name: '测试$id', rank: rank, squad: '1中队', platoon: '1排', dutyRoles: dutyRoles);
}

Post _makePost({
  PostMatchMode matchMode = PostMatchMode.rank,
  List<String> rankRequirements = const [],
  List<Position> positions = const [],
}) {
  return Post(
    id: 1,
    name: '测试哨位',
    matchMode: matchMode,
    rankRequirements: rankRequirements,
    positions: positions,
  );
}

Position _makePosition({
  required int id,
  required String name,
  List<String> allowedRanks = const [],
}) {
  return Position(id: id, name: name, allowedRanks: allowedRanks);
}

SchedulingRules _makeRules() => SchedulingRules();

class _FakePersonnelRepo implements PersonnelRepository {
  @override Future<List<Personnel>> getAll({String? squad, String? platoon, String? query}) async => [];
  @override Future<Personnel?> getById(int id) async => null;
  @override Future<Personnel> create(Personnel p) async => p;
  @override Future<Personnel> update(Personnel p) async => p;
  @override Future<void> delete(int id) async {}
  @override Future<List<Personnel>> getActive() async => [];
  @override
  Future<List<Personnel>> getAvailable({required DateTime date, required DateTime startTime, required DateTime endTime}) async => [];
}

class _FakePostRepo implements PostRepository {
  @override Future<List<Post>> getAll() async => [];
  @override Future<Post?> getById(int id) async => null;
  @override Future<Post> create(Post p) async => p;
  @override Future<Post> update(Post p) async => p;
  @override Future<void> delete(int id) async {}
  @override Future<List<Post>> getRequired() async => [];
  @override Future<List<String>> getAllPositionNames() async => [];
}

class _FakeScheduleRepo implements ScheduleRepository {
  @override Future<List<Schedule>> getByDate(DateTime date) async => [];
  @override Future<List<Schedule>> getByDateRange(DateTime start, DateTime end) async => [];
  @override Future<List<Schedule>> getByPostId(int postId, DateTime date) async => [];
  @override Future<Schedule?> getById(int id) async => null;
  @override Future<Schedule> create(Schedule s) async => s;
  @override Future<List<Schedule>> createBatch(List<Schedule> schedules) async => schedules;
  @override Future<Schedule> update(Schedule s) async => s;
  @override Future<void> delete(int id) async {}
  @override Future<void> deleteByDate(DateTime date) async {}
  @override Future<List<Schedule>> getByPersonnelId(int personnelId, DateTime start, DateTime end) async => [];
}

class _FakeRulesRepo implements RulesRepository {
  @override Future<SchedulingRules?> get() async => _makeRules();
  @override Future<SchedulingRules> save(SchedulingRules rules) async => rules;
  @override Future<SchedulingRules> reset() async => _makeRules();
}

class _FakeConflictDetector implements ConflictDetector {
  @override Future<void> preloadDaySchedules(DateTime date, List<int> personnelIds) async {}
  @override void addDaySchedule(Schedule schedule) {}
  @override void clearDayCache(DateTime date) {}
  @override void clearAllCache() {}
  @override Future<bool> hasUnavailableTimeConflict(Personnel person, DateTime scheduleStart, DateTime scheduleEnd) async => false;
  @override Future<bool> exceedsMaxShiftsPerDay(Personnel person, DateTime date, SchedulingRules rules) async => false;
  @override Future<bool> hasInsufficientRest(Personnel person, DateTime scheduleStart, SchedulingRules rules) async => false;
  @override bool meetsRankRequirement(Personnel person, Post post, {int? positionIndex}) => true;
  @override bool meetsDutyRoleRequirement(Personnel person, Position position) => true;
  @override Future<ConflictResult> detectAll({required Personnel person, required Post post, required DateTime scheduleStart, required DateTime scheduleEnd, required DateTime date, required SchedulingRules rules}) async => ConflictResult.noConflict();
  @override bool hasConsecutiveShiftConflict({required int personnelId, required DateTime startTime, required DateTime endTime, required Map<int, List<ShiftSlotInfo>> assignedPersonnel}) => false;
  @override bool hasSameShiftYesterday({required int personnelId, required int postId, required DateTime date, required List<Schedule> recentSchedules}) => false;
  @override bool hasOvernightToMorningConflict({required int personnelId, required DateTime scheduleStart, required List<Schedule> recentSchedules}) => false;
}

void main() {
  late SchedulingServiceImpl service;

  setUp(() {
    service = SchedulingServiceImpl(
      personnelRepo: _FakePersonnelRepo(),
      postRepo: _FakePostRepo(),
      scheduleRepo: _FakeScheduleRepo(),
      rulesRepo: _FakeRulesRepo(),
      conflictDetector: _FakeConflictDetector(),
    );
  });

  group('matchesPostRequirements - Rank模式', () {
    test('rankRequirements为空 → 任何军衔通过', () {
      final post = _makePost(matchMode: PostMatchMode.rank);
      final person = _makePerson(1, rank: '列兵');
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('军衔匹配 → 通过', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        rankRequirements: ['下士', '中士'],
      );
      final person = _makePerson(1, rank: '下士');
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('军衔不匹配 → 拒绝', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        rankRequirements: ['下士', '中士'],
      );
      final person = _makePerson(1, rank: '列兵');
      expect(service.matchesPostRequirements(person, post), isFalse);
    });

    test('有岗位配置但允许军衔为空 → 通过', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        rankRequirements: ['下士'],
        positions: [_makePosition(id: 1, name: '哨长', allowedRanks: [])],
      );
      final person = _makePerson(1, rank: '下士');
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('有岗位配置且匹配允许军衔 → 通过', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        rankRequirements: ['下士'],
        positions: [_makePosition(id: 1, name: '哨长', allowedRanks: ['下士', '中士'])],
      );
      final person = _makePerson(1, rank: '下士');
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('有岗位配置但军衔不匹配 → 拒绝', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        rankRequirements: [],
        positions: [_makePosition(id: 1, name: '哨长', allowedRanks: ['下士', '中士'])],
      );
      final person = _makePerson(1, rank: '列兵');
      expect(service.matchesPostRequirements(person, post), isFalse);
    });

    test('多岗位中有一个匹配 → 通过', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        positions: [
          _makePosition(id: 1, name: '哨长', allowedRanks: ['中士']),
          _makePosition(id: 2, name: '副哨', allowedRanks: ['下士', '列兵']),
        ],
      );
      final person = _makePerson(1, rank: '列兵');
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('多岗位全部不匹配 → 拒绝', () {
      final post = _makePost(
        matchMode: PostMatchMode.rank,
        rankRequirements: [],
        positions: [
          _makePosition(id: 1, name: '哨长', allowedRanks: ['中士']),
          _makePosition(id: 2, name: '副哨', allowedRanks: ['上等兵']),
        ],
      );
      final person = _makePerson(1, rank: '列兵');
      expect(service.matchesPostRequirements(person, post), isFalse);
    });
  });

  group('matchesPostRequirements - DutyRole模式', () {
    test('哨位无岗位配置 → 任何人员通过', () {
      final post = _makePost(matchMode: PostMatchMode.dutyRole);
      final person = _makePerson(1, rank: '列兵', dutyRoles: ['领班员']);
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('人员岗位与哨位岗位匹配 → 通过', () {
      final post = _makePost(
        matchMode: PostMatchMode.dutyRole,
        positions: [
          _makePosition(id: 1, name: '领班员'),
          _makePosition(id: 2, name: '主哨'),
        ],
      );
      final person = _makePerson(1, rank: '列兵', dutyRoles: ['领班员', '副哨']);
      expect(service.matchesPostRequirements(person, post), isTrue);
    });

    test('人员岗位与哨位岗位不匹配 → 拒绝', () {
      final post = _makePost(
        matchMode: PostMatchMode.dutyRole,
        positions: [
          _makePosition(id: 1, name: '领班员'),
          _makePosition(id: 2, name: '主哨'),
        ],
      );
      final person = _makePerson(1, rank: '列兵', dutyRoles: ['副哨', '游动哨']);
      expect(service.matchesPostRequirements(person, post), isFalse);
    });

    test('人员无dutyRoles → 拒绝', () {
      final post = _makePost(
        matchMode: PostMatchMode.dutyRole,
        positions: [_makePosition(id: 1, name: '领班员')],
      );
      final person = _makePerson(1, rank: '列兵', dutyRoles: []);
      expect(service.matchesPostRequirements(person, post), isFalse);
    });

    test('哨位无岗位配置但人员有岗位 → 通过（不限制）', () {
      final post = _makePost(matchMode: PostMatchMode.dutyRole, positions: []);
      final person = _makePerson(1, rank: '列兵', dutyRoles: ['领班员']);
      expect(service.matchesPostRequirements(person, post), isTrue);
    });
  });
}
