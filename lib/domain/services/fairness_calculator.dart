import 'dart:math';
import '../entities/personnel.dart';
import '../entities/schedule.dart';

class FairnessCalculator {
  final int windowDays;
  final double lunchWeight;
  final double nightWeight;
  final double holidayWeight;
  final double dawnExtraWeight;
  final double timeDecayFactor;

  const FairnessCalculator({
    this.windowDays = 30,
    this.lunchWeight = 1.5,
    this.nightWeight = 2.5,
    this.holidayWeight = 2.0,
    this.dawnExtraWeight = 1.3,
    this.timeDecayFactor = 7.0,
  });

  Map<int, double> calculateDayScores(
    List<Personnel> personnel, {
    required List<Schedule> recentSchedules,
    List<DateTime> holidays = const [],
  }) {
    final cutoff = DateTime.now().subtract(Duration(days: windowDays));
    final scores = <int, double>{};

    for (final person in personnel) {
      final id = person.id ?? 0;
      double weightedTotal = 0.0;
      int effectiveDays = 0;

      for (final schedule in recentSchedules) {
        if (!schedule.isDayShift) continue;
        if (!schedule.personnelIds.contains(person.id)) continue;
        if (schedule.date.isBefore(cutoff)) continue;

        final daysAgo = DateTime.now().difference(schedule.date).inDays;
        final decay = exp(-daysAgo / timeDecayFactor);

        double multiplier = 1.0;
        if (_isLunchTime(schedule)) {
          multiplier = lunchWeight;
        }
        if (_isHoliday(schedule.date, holidays)) {
          multiplier *= holidayWeight;
        }
        weightedTotal += schedule.scoreValue * multiplier * decay;
        effectiveDays++;
      }

      scores[id] = effectiveDays > 0 ? weightedTotal / effectiveDays : 0.0;
    }
    return scores;
  }

  Map<int, double> calculateNightScores(
    List<Personnel> personnel, {
    required List<Schedule> recentSchedules,
    List<DateTime> holidays = const [],
  }) {
    final cutoff = DateTime.now().subtract(Duration(days: windowDays));
    final scores = <int, double>{};

    for (final person in personnel) {
      final id = person.id ?? 0;
      double weightedTotal = 0.0;
      int effectiveDays = 0;

      for (final schedule in recentSchedules) {
        if (schedule.isDayShift) continue;
        if (!schedule.personnelIds.contains(person.id)) continue;
        if (schedule.date.isBefore(cutoff)) continue;

        final daysAgo = DateTime.now().difference(schedule.date).inDays;
        final decay = exp(-daysAgo / timeDecayFactor);

        double multiplier = nightWeight;
        if (_isDawnTime(schedule)) {
          multiplier *= dawnExtraWeight;
        }
        if (_isHoliday(schedule.date, holidays)) {
          multiplier *= holidayWeight;
        }
        weightedTotal += schedule.scoreValue * multiplier * decay;
        effectiveDays++;
      }

      scores[id] = effectiveDays > 0 ? weightedTotal / effectiveDays : 0.0;
    }
    return scores;
  }

  Map<int, double> calculateCombinedScores(
    List<Personnel> personnel, {
    required List<Schedule> recentSchedules,
    List<DateTime> holidays = const [],
  }) {
    final dayScores = calculateDayScores(
      personnel,
      recentSchedules: recentSchedules,
      holidays: holidays,
    );
    final nightScores = calculateNightScores(
      personnel,
      recentSchedules: recentSchedules,
      holidays: holidays,
    );

    final combined = <int, double>{};
    for (final person in personnel) {
      final id = person.id ?? 0;
      combined[id] = (dayScores[id] ?? 0.0) + (nightScores[id] ?? 0.0);
    }
    return combined;
  }

  ({Map<int, double> dayScores, Map<int, double> nightScores, Map<int, double> combinedScores}) calculateAllScores(
    List<Personnel> personnel, {
    required List<Schedule> recentSchedules,
    List<DateTime> holidays = const [],
  }) {
    final dayScores = calculateDayScores(
      personnel,
      recentSchedules: recentSchedules,
      holidays: holidays,
    );
    final nightScores = calculateNightScores(
      personnel,
      recentSchedules: recentSchedules,
      holidays: holidays,
    );
    final combined = <int, double>{};
    for (final person in personnel) {
      final id = person.id ?? 0;
      combined[id] = (dayScores[id] ?? 0.0) + (nightScores[id] ?? 0.0);
    }

    return (dayScores: dayScores, nightScores: nightScores, combinedScores: combined);
  }

  bool _isLunchTime(Schedule schedule) {
    final lunchStart = DateTime(
      schedule.startTime.year,
      schedule.startTime.month,
      schedule.startTime.day,
      11,
      0,
    );
    final lunchEnd = DateTime(
      schedule.startTime.year,
      schedule.startTime.month,
      schedule.startTime.day,
      14,
      0,
    );
    return schedule.startTime.isBefore(lunchEnd) &&
        schedule.endTime.isAfter(lunchStart);
  }

  bool _isDawnTime(Schedule schedule) {
    final dawnStart = DateTime(
      schedule.startTime.year,
      schedule.startTime.month,
      schedule.startTime.day,
      0,
      0,
    );
    final dawnEnd = DateTime(
      schedule.startTime.year,
      schedule.startTime.month,
      schedule.startTime.day,
      6,
      0,
    );
    return schedule.startTime.isBefore(dawnEnd) &&
        schedule.endTime.isAfter(dawnStart);
  }

  bool _isHoliday(DateTime date, List<DateTime> holidays) {
    return holidays.any((h) =>
        h.year == date.year && h.month == date.month && h.day == date.day);
  }
}
