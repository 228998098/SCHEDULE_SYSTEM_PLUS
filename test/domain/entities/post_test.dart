import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/domain/entities/post.dart';
import 'package:schedule_system_plus/domain/entities/enums.dart';

void main() {
  group('Post', () {
    test('should create with default values', () {
      final post = Post(name: '大门哨');

      expect(post.name, '大门哨');
      expect(post.requiredPersonnel, 1);
      expect(post.matchMode, PostMatchMode.rank);
      expect(post.scoreWeight, 1.0);
      expect(post.isRequired, true);
      expect(post.shiftConfigMode, ShiftConfigMode.evenDistribution);
    });

    test('should create with custom shift configuration', () {
      final post = Post(
        name: '监控哨',
        requiredPersonnel: 2,
        matchMode: PostMatchMode.dutyRole,
        shiftConfigMode: ShiftConfigMode.custom,
        shiftsPerDay: 3,
        shiftDurationMinutes: 480,
        dayStartTime: '06:00',
      );

      expect(post.requiredPersonnel, 2);
      expect(post.matchMode, PostMatchMode.dutyRole);
      expect(post.shiftsPerDay, 3);
      expect(post.shiftDurationMinutes, 480);
      expect(post.dayStartTime, '06:00');
    });

    test('should copyWith update fields correctly', () {
      final post = Post(name: '大门哨');
      final updated = post.copyWith(name: '侧门哨', requiredPersonnel: 2);

      expect(updated.name, '侧门哨');
      expect(updated.requiredPersonnel, 2);
      expect(updated.scoreWeight, 1.0);
    });

    test('should serialize to and from JSON', () {
      final post = Post(
        name: '弹药库哨',
        requiredPersonnel: 2,
        matchMode: PostMatchMode.rank,
        rankRequirements: ['上等兵', '下士'],
        scoreWeight: 1.2,
        shiftsPerDay: 3,
        shiftDurationMinutes: 480,
      );

      final json = post.toJson();
      final deserialized = Post.fromJson(json);

      expect(deserialized.name, post.name);
      expect(deserialized.requiredPersonnel, post.requiredPersonnel);
      expect(deserialized.matchMode, post.matchMode);
      expect(deserialized.scoreWeight, post.scoreWeight);
      expect(deserialized.shiftsPerDay, post.shiftsPerDay);
    });

    test('should have equality based on id', () {
      final a = Post(id: 1, name: '大门哨');
      final b = Post(id: 1, name: '大门哨');
      expect(a == b, true);
    });

    test('Position should work correctly', () {
      final position = Position(
        id: 1,
        name: '哨长',
        requiredCount: 1,
        allowedRanks: ['下士', '中士'],
      );

      expect(position.name, '哨长');
      expect(position.requiredCount, 1);
      expect(position.allowedRanks, ['下士', '中士']);
    });

    test('CustomShiftSlot should work correctly', () {
      final slot = CustomShiftSlot(
        label: '早班',
        startTime: '06:00',
        endTime: '14:00',
        requiredPersonnel: 2,
      );

      expect(slot.label, '早班');
      expect(slot.startTime, '06:00');
      expect(slot.endTime, '14:00');
      expect(slot.requiredPersonnel, 2);
    });
  });
}