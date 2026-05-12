class FairnessStats {
  final Map<int, double> dayScores;
  final Map<int, double> nightScores;
  final Map<int, int> totalShifts;
  final double averageDayScore;
  final double averageNightScore;
  final double maxDeviation;

  const FairnessStats({
    this.dayScores = const {},
    this.nightScores = const {},
    this.totalShifts = const {},
    this.averageDayScore = 0.0,
    this.averageNightScore = 0.0,
    this.maxDeviation = 0.0,
  });
}

class WorkloadStats {
  final Map<int, int> shiftsByPersonnel;
  final Map<int, double> scoresByPersonnel;
  final Map<int, int> shiftsByPost;

  const WorkloadStats({
    this.shiftsByPersonnel = const {},
    this.scoresByPersonnel = const {},
    this.shiftsByPost = const {},
  });
}

abstract class StatisticsRepository {
  Future<FairnessStats> getFairnessStats({
    required DateTime start,
    required DateTime end,
  });

  Future<WorkloadStats> getWorkloadStats({
    required DateTime start,
    required DateTime end,
  });

  Future<Map<String, int>> getShiftDistribution({
    required DateTime start,
    required DateTime end,
  });
}