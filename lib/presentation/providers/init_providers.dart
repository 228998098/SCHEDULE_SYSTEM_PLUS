import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/database_helper.dart';
import '../../data/repositories/personnel_repository_impl.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../data/repositories/schedule_repository_impl.dart';
import '../../data/repositories/rules_repository_impl.dart';
import '../../data/repositories/rotation_pool_repository_impl.dart';
import '../../data/repositories/today_duty_repository_impl.dart';
import '../../data/repositories/statistics_repository_impl.dart';
import '../../data/repositories/import_export_repository_impl.dart';
import '../../data/repositories/backup_repository_impl.dart';
import '../../data/repositories/custom_status_template_repository_impl.dart';
import '../../domain/repositories/personnel_repository.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/repositories/rules_repository.dart';
import '../../domain/repositories/rotation_pool_repository.dart';
import '../../domain/repositories/today_duty_repository.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/repositories/import_export_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/repositories/custom_status_template_repository.dart';
import '../../domain/services/scheduling_service.dart';
import '../../domain/services/conflict_detector.dart';
import '../../data/services/scheduling_service_impl.dart';
import '../../data/services/conflict_detector_impl.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final personnelRepositoryProvider = Provider<PersonnelRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return PersonnelRepositoryImpl(db);
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return PostRepositoryImpl(db);
});

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return ScheduleRepositoryImpl(db);
});

final rulesRepositoryProvider = Provider<RulesRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return RulesRepositoryImpl(db);
});

final todayDutyRepositoryProvider = Provider<TodayDutyRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return TodayDutyRepositoryImpl(db);
});

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return StatisticsRepositoryImpl(db);
});

final importExportRepositoryProvider = Provider<ImportExportRepository>((ref) {
  return ImportExportRepositoryImpl();
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return BackupRepositoryImpl(db);
});

final customStatusTemplateRepositoryProvider = Provider<CustomStatusTemplateRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return CustomStatusTemplateRepositoryImpl(db);
});

final conflictDetectorProvider = Provider<ConflictDetector>((ref) {
  return ConflictDetectorImpl(
    scheduleRepo: ref.watch(scheduleRepositoryProvider),
  );
});

final rotationPoolRepositoryProvider = Provider<RotationPoolRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return RotationPoolRepositoryImpl(db);
});

final schedulingServiceProvider = Provider<SchedulingService>((ref) {
  return SchedulingServiceImpl(
    personnelRepo: ref.watch(personnelRepositoryProvider),
    postRepo: ref.watch(postRepositoryProvider),
    scheduleRepo: ref.watch(scheduleRepositoryProvider),
    rulesRepo: ref.watch(rulesRepositoryProvider),
    conflictDetector: ref.watch(conflictDetectorProvider),
    rotationPoolRepo: ref.watch(rotationPoolRepositoryProvider),
  );
});