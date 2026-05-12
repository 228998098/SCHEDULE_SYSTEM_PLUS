class V2RotationPool {
  V2RotationPool._();

  static const int version = 2;

  static String get createRotationPoolsTable => '''
    CREATE TABLE IF NOT EXISTS rotation_pools (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      personnel_ids TEXT NOT NULL,
      daily_count INTEGER NOT NULL DEFAULT 1,
      time_ranges TEXT DEFAULT '',
      enabled INTEGER NOT NULL DEFAULT 1,
      start_date TEXT,
      end_date TEXT,
      created_at TEXT NOT NULL DEFAULT (datetime('now')),
      updated_at TEXT
    )
  ''';

  static String get addSchedulingRulesFields => '''
    ALTER TABLE scheduling_rules ADD COLUMN max_shifts_per_day INTEGER DEFAULT 4;
    ALTER TABLE scheduling_rules ADD COLUMN max_consecutive_days INTEGER DEFAULT 2;
    ALTER TABLE scheduling_rules ADD COLUMN lunch_start_time TEXT DEFAULT '11:30';
    ALTER TABLE scheduling_rules ADD COLUMN lunch_end_time TEXT DEFAULT '14:00';
    ALTER TABLE scheduling_rules ADD COLUMN night_shift_start_time TEXT DEFAULT '22:00';
    ALTER TABLE scheduling_rules ADD COLUMN night_shift_end_time TEXT DEFAULT '06:00';
    ALTER TABLE scheduling_rules ADD COLUMN fairness_alert_threshold REAL DEFAULT 2.0;
  ''';

  static List<String> get newTables => [
        createRotationPoolsTable,
      ];
}
