import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/domain/entities/schedule.dart';
import 'package:schedule_system_plus/domain/entities/enums.dart';

void main() {
  group('Schedule', () {
    test('should create with default values', () {
      final schedule = Schedule(
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 1,
      );

      expect(schedule.postId, 1);
      expect(schedule.status, ShiftStatus.scheduled);
      expect(schedule.isDayShift, true);
      expect(schedule.scoreValue, 1.0);
      expect(schedule.personnelIds, isEmpty);
    });

    test('should calculate duration correctly', () {
      final schedule = Schedule(
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 1,
      );

      expect(schedule.duration.inHours, 4);
    });

    test('should mark as night shift', () {
      final schedule = Schedule(
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 22, 0),
        endTime: DateTime(2026, 5, 11, 6, 0),
        postId: 1,
        isDayShift: false,
        scoreValue: 2.5,
      );

      expect(schedule.isDayShift, false);
      expect(schedule.scoreValue, 2.5);
    });

    test('should copyWith update fields correctly', () {
      final schedule = Schedule(
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 1,
      );

      final updated = schedule.copyWith(
        status: ShiftStatus.ongoing,
        personnelIds: [1, 2, 3],
      );

      expect(updated.status, ShiftStatus.ongoing);
      expect(updated.personnelIds, [1, 2, 3]);
      expect(updated.postId, 1);
    });

    test('should serialize to and from JSON', () {
      final schedule = Schedule(
        id: 1,
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 1,
        personnelIds: [1, 2],
        status: ShiftStatus.scheduled,
        isDayShift: true,
        scoreValue: 1.0,
      );

      final json = schedule.toJson();
      final deserialized = Schedule.fromJson(json);

      expect(deserialized.id, schedule.id);
      expect(deserialized.postId, schedule.postId);
      expect(deserialized.status, schedule.status);
      expect(deserialized.personnelIds, schedule.personnelIds);
    });

    test('should have equality based on id', () {
      final a = Schedule(
        id: 1,
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 1,
      );
      final b = Schedule(
        id: 1,
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 2,
      );

      expect(a == b, true);
    });

    test('should handle modification tracking', () {
      final schedule = Schedule(
        date: DateTime(2026, 5, 10),
        startTime: DateTime(2026, 5, 10, 8, 0),
        endTime: DateTime(2026, 5, 10, 12, 0),
        postId: 1,
        modificationNote: '人员调整',
        modifiedBy: 1,
      );

      expect(schedule.modificationNote, '人员调整');
      expect(schedule.modifiedBy, 1);
    });
  });
}