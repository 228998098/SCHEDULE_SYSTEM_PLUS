import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/domain/entities/personnel.dart';
import 'package:schedule_system_plus/domain/entities/enums.dart';
import 'package:schedule_system_plus/domain/entities/unavailable_time.dart';

void main() {
  group('Personnel', () {
    test('should create with default values', () {
      final personnel = Personnel(
        name: '张三',
        rank: '上等兵',
        squad: '一班',
        platoon: '一排',
      );

      expect(personnel.name, '张三');
      expect(personnel.rank, '上等兵');
      expect(personnel.squad, '一班');
      expect(personnel.platoon, '一排');
      expect(personnel.status, PersonnelStatus.active);
      expect(personnel.isNewRecruit, false);
      expect(personnel.fairnessScoreDay, 0.0);
      expect(personnel.fairnessScoreNight, 0.0);
      expect(personnel.totalShiftsCount, 0);
    });

    test('should create with new recruit settings', () {
      final joinDate = DateTime(2026, 5, 1);
      final personnel = Personnel(
        name: '李四',
        rank: '列兵',
        squad: '二班',
        platoon: '二排',
        isNewRecruit: true,
        recruitGraceDays: 7,
        recruitJoinDate: joinDate,
      );

      expect(personnel.isNewRecruit, true);
      expect(personnel.recruitGraceDays, 7);
      expect(personnel.recruitJoinDate, joinDate);
    });

    test('should copyWith update fields correctly', () {
      final personnel = Personnel(
        name: '张三',
        rank: '上等兵',
        squad: '一班',
        platoon: '一排',
      );

      final updated = personnel.copyWith(
        name: '张四',
        status: PersonnelStatus.vacation,
      );

      expect(updated.name, '张四');
      expect(updated.status, PersonnelStatus.vacation);
      expect(updated.squad, '一班');
      expect(updated.rank, '上等兵');
    });

    test('should serialize to and from JSON', () {
      final personnel = Personnel(
        name: '王五',
        rank: '下士',
        squad: '一班',
        platoon: '一排',
        status: PersonnelStatus.training,
        isNewRecruit: false,
        fairnessScoreDay: 5.0,
        fairnessScoreNight: 3.0,
        totalShiftsCount: 10,
      );

      final json = personnel.toJson();
      final deserialized = Personnel.fromJson(json);

      expect(deserialized.name, personnel.name);
      expect(deserialized.rank, personnel.rank);
      expect(deserialized.status, personnel.status);
      expect(deserialized.fairnessScoreDay, personnel.fairnessScoreDay);
      expect(deserialized.fairnessScoreNight, personnel.fairnessScoreNight);
      expect(deserialized.totalShiftsCount, personnel.totalShiftsCount);
    });

    test('should have equality based on id', () {
      final a = Personnel(
        id: 1,
        name: '张三',
        rank: '上等兵',
        squad: '一班',
        platoon: '一排',
      );
      final b = Personnel(
        id: 1,
        name: '张三(副本)',
        rank: '上等兵',
        squad: '一班',
        platoon: '一排',
      );

      expect(a == b, true);
      expect(a.hashCode, b.hashCode);
    });

    test('should have different equality for different ids', () {
      final a = Personnel(
        id: 1,
        name: '张三',
        rank: '上等兵',
        squad: '一班',
        platoon: '一排',
      );
      final b = Personnel(
        id: 2,
        name: '张三',
        rank: '上等兵',
        squad: '一班',
        platoon: '一排',
      );

      expect(a == b, false);
    });

    test('should handle unavailable times', () {
      final unavailable = UnavailableTime(
        personnelId: 1,
        startDatetime: DateTime(2026, 5, 10, 8, 0),
        endDatetime: DateTime(2026, 5, 10, 12, 0),
        reason: '外出就医',
      );

      final personnel = Personnel(
        id: 1,
        name: '赵六',
        rank: '中士',
        squad: '一班',
        platoon: '一排',
        unavailableTimes: [unavailable],
      );

      expect(personnel.unavailableTimes.length, 1);
      expect(personnel.unavailableTimes.first.reason, '外出就医');
    });

    test('FixedShiftPeriod should be immutable', () {
      final period = FixedShiftPeriod(
        startTime: '08:00',
        endTime: '12:00',
        label: '上午班',
      );

      expect(period.startTime, '08:00');
      expect(period.endTime, '12:00');
      expect(period.label, '上午班');
    });
  });
}