import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/domain/entities/personnel.dart';
import 'package:schedule_system_plus/domain/entities/schedule.dart';
import 'package:schedule_system_plus/domain/services/fairness_calculator.dart';

Personnel _makePerson(int id, {String name = 'Test'}) {
  return Personnel(id: id, name: '$name$id', rank: '列兵', squad: '1中队', platoon: '1排');
}

Schedule _makeDaySchedule({
  int id = 0,
  required DateTime date,
  required int startHour,
  required int endHour,
  List<int> personnelIds = const [1],
  double scoreValue = 1.0,
}) {
  final start = DateTime(date.year, date.month, date.day, startHour, 0);
  final end = DateTime(date.year, date.month, date.day, endHour, 0);
  return Schedule(
    id: id,
    date: date,
    startTime: start,
    endTime: end,
    postId: 1,
    personnelIds: personnelIds,
    isDayShift: true,
    scoreValue: scoreValue,
  );
}

Schedule _makeNightSchedule({
  int id = 0,
  required DateTime date,
  required int startHour,
  required int endHour,
  List<int> personnelIds = const [1],
  double scoreValue = 1.0,
}) {
  final nextDay = endHour < startHour;
  final start = DateTime(date.year, date.month, date.day, startHour, 0);
  final end = DateTime(
    date.year,
    date.month,
    date.day + (nextDay ? 1 : 0),
    endHour,
    0,
  );
  return Schedule(
    id: id,
    date: date,
    startTime: start,
    endTime: end,
    postId: 2,
    personnelIds: personnelIds,
    isDayShift: false,
    scoreValue: scoreValue,
  );
}

void main() {
  group('FairnessCalculator', () {
    final calculator = FairnessCalculator();

    group('calculateDayScores', () {
      test('returns zero for personnel with no schedules', () {
        final personnel = [_makePerson(1), _makePerson(2)];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: [],
        );
        expect(scores[1], 0.0);
        expect(scores[2], 0.0);
      });

      test('accumulates day shift scores with time decay averaging', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeDaySchedule(
            id: 1,
            date: today,
            startHour: 6,
            endHour: 10,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
          _makeDaySchedule(
            id: 2,
            date: today.subtract(const Duration(days: 1)),
            startHour: 6,
            endHour: 10,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: schedules,
        );
        expect(scores[1], greaterThan(0.9));
        expect(scores[1], lessThan(1.1));
      });

      test('applies lunch weight (1.5x) to shifts overlapping 11:00-14:00', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeDaySchedule(
            id: 1,
            date: today,
            startHour: 11,
            endHour: 14,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: schedules,
        );
        expect(scores[1], 1.5);
      });

      test('applies holiday weight (2.0x) to holiday dates', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeDaySchedule(
            id: 1,
            date: today,
            startHour: 6,
            endHour: 10,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: schedules,
          holidays: [today],
        );
        expect(scores[1], 2.0);
      });

      test('lunch + holiday weight multiply correctly (1.5 * 2.0 = 3.0)', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeDaySchedule(
            id: 1,
            date: today,
            startHour: 11,
            endHour: 14,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: schedules,
          holidays: [today],
        );
        expect(scores[1], closeTo(3.0, 0.0001));
      });

      test('ignores night shifts', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeNightSchedule(
            id: 1,
            date: today,
            startHour: 22,
            endHour: 6,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: schedules,
        );
        expect(scores[1], 0.0);
      });

      test('filters out schedules outside window (default 30 days)', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeDaySchedule(
            id: 1,
            date: today.subtract(const Duration(days: 35)),
            startHour: 6,
            endHour: 10,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
          _makeDaySchedule(
            id: 2,
            date: today,
            startHour: 6,
            endHour: 10,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: schedules,
        );
        expect(scores[1], 1.0);
      });
    });

    group('calculateNightScores', () {
      test('returns zero for personnel with no night schedules', () {
        final personnel = [_makePerson(1)];
        final scores = calculator.calculateNightScores(
          personnel,
          recentSchedules: [],
        );
        expect(scores[1], 0.0);
      });

      test('applies night weight (2.5x)', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeNightSchedule(
            id: 1,
            date: today,
            startHour: 22,
            endHour: 2,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateNightScores(
          personnel,
          recentSchedules: schedules,
        );
        expect(scores[1], 2.5);
      });

      test('applies dawn extra weight (0-6) *1.3 on top of night (2.5*1.3=3.25)', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final schedules = [
          _makeNightSchedule(
            id: 1,
            date: today,
            startHour: 0,
            endHour: 6,
            personnelIds: [1],
            scoreValue: 1.0,
          ),
        ];
        final scores = calculator.calculateNightScores(
          personnel,
          recentSchedules: schedules,
        );
        expect(scores[1], closeTo(3.25, 0.0001));
      });
    });

    group('calculateCombinedScores', () {
      test('sums day and night scores', () {
        final personnel = [_makePerson(1)];
        final today = DateTime.now();
        final daySchedule =
            _makeDaySchedule(id: 1, date: today, startHour: 6, endHour: 10);
        final nightSchedule = _makeNightSchedule(
          id: 2,
          date: today,
          startHour: 22,
          endHour: 2,
        );
        final scores = calculator.calculateCombinedScores(
          personnel,
          recentSchedules: [daySchedule, nightSchedule],
        );
        expect(scores[1], closeTo(3.5, 0.0001));
      });
    });

    group('Fairness over time', () {
      test('rotation distributes scores approximately evenly over 7 days', () {
        const numPeople = 4;
        final personnel =
            List.generate(numPeople, (i) => _makePerson(i + 1));
        final today = DateTime.now();

        final allSchedules = <Schedule>[];
        var scheduleId = 1;

        final rotationOrder = [0, 1, 2, 3, 0, 2, 1, 3, 0, 3, 1, 2, 0, 1];
        for (var day = 0; day < 7; day++) {
          final date = today.add(Duration(days: day));
          for (var slot = 0; slot < 2; slot++) {
            final pid = rotationOrder[day * 2 + slot] + 1;
            allSchedules.add(_makeDaySchedule(
              id: scheduleId++,
              date: date,
              startHour: 6,
              endHour: 10,
              personnelIds: [pid],
              scoreValue: 1.0,
            ));
          }
        }

        final scores = calculator.calculateDayScores(
          personnel,
          recentSchedules: allSchedules,
        );

        final values = scores.values.toList();
        final maxScore = values.reduce((a, b) => a > b ? a : b);
        final minScore = values.reduce((a, b) => a < b ? a : b);

        final diffPercent =
            maxScore > 0 ? (maxScore - minScore) / maxScore : 0.0;
        expect(diffPercent, lessThanOrEqualTo(0.35));
      });
    });
  });
}
