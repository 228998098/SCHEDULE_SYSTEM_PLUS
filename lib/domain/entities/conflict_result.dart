enum ConflictType {
  unavailableTime,
  statusConstraint,
  maxShiftsPerDay,
  insufficientRest,
  rankRequirement,
  dutyRoleRequirement,
  lunchConflict,
  consecutiveShift,
  overnightToMorning,
  sameShiftNextDay,
}

class ConflictResult {
  final bool hasConflict;
  final List<ConflictType> types;
  final String message;

  const ConflictResult._({
    required this.hasConflict,
    this.types = const [],
    this.message = '',
  });

  factory ConflictResult.noConflict() =>
      const ConflictResult._(hasConflict: false);

  factory ConflictResult.withConflict({
    required List<ConflictType> types,
    required String message,
  }) =>
      ConflictResult._(hasConflict: true, types: types, message: message);
}
