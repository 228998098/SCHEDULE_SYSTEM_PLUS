class V1InitialSchema {
  V1InitialSchema._();

  static const int version = 1;

  static String get createPersonnelTable => '''
    CREATE TABLE IF NOT EXISTS personnel (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      rank TEXT NOT NULL,
      squad TEXT NOT NULL,
      platoon TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'active',
      custom_status_label TEXT,
      is_new_recruit INTEGER NOT NULL DEFAULT 0,
      recruit_grace_days INTEGER,
      recruit_join_date TEXT,
      duty_role_ids TEXT DEFAULT '',
      fairness_score_day REAL NOT NULL DEFAULT 0.0,
      fairness_score_night REAL NOT NULL DEFAULT 0.0,
      total_shifts_count INTEGER NOT NULL DEFAULT 0,
      effective_days_in_service INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT
    )
  ''';

  static String get createPostsTable => '''
    CREATE TABLE IF NOT EXISTS posts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      required_personnel INTEGER NOT NULL DEFAULT 1,
      match_mode TEXT NOT NULL DEFAULT 'rank',
      rank_requirements TEXT DEFAULT '',
      positions TEXT DEFAULT '[]',
      require_different_ranks INTEGER NOT NULL DEFAULT 0,
      score_weight REAL NOT NULL DEFAULT 1.0,
      is_required INTEGER NOT NULL DEFAULT 1,
      shift_config_mode TEXT NOT NULL DEFAULT 'evenDistribution',
      shifts_per_day INTEGER,
      shift_duration_minutes INTEGER,
      day_start_time TEXT,
      custom_shift_slots TEXT DEFAULT '[]',
      created_at TEXT NOT NULL,
      updated_at TEXT
    )
  ''';

  static String get createSchedulesTable => '''
    CREATE TABLE IF NOT EXISTS schedules (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT NOT NULL,
      start_time TEXT NOT NULL,
      end_time TEXT NOT NULL,
      post_id INTEGER NOT NULL,
      personnel_ids TEXT DEFAULT '',
      status TEXT NOT NULL DEFAULT 'scheduled',
      is_day_shift INTEGER NOT NULL DEFAULT 1,
      score_value REAL NOT NULL DEFAULT 1.0,
      modification_note TEXT,
      modified_by INTEGER,
      modified_at TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
    )
  ''';

  static String get createSchedulePersonnelTable => '''
    CREATE TABLE IF NOT EXISTS schedule_personnel (
      schedule_id INTEGER NOT NULL,
      personnel_id INTEGER NOT NULL,
      PRIMARY KEY (schedule_id, personnel_id),
      FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE,
      FOREIGN KEY (personnel_id) REFERENCES personnel(id) ON DELETE CASCADE
    )
  ''';

  static String get createUnavailableTimesTable => '''
    CREATE TABLE IF NOT EXISTS unavailable_times (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      personnel_id INTEGER NOT NULL,
      mode TEXT NOT NULL DEFAULT 'unavailable',
      start_datetime TEXT NOT NULL,
      end_datetime TEXT NOT NULL,
      reason TEXT NOT NULL DEFAULT '',
      is_recurring INTEGER NOT NULL DEFAULT 0,
      recurring_type TEXT,
      weekdays TEXT DEFAULT '',
      recurring_end_date TEXT,
      template TEXT,
      template_params TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (personnel_id) REFERENCES personnel(id) ON DELETE CASCADE
    )
  ''';

  static String get createSchedulingRulesTable => '''
    CREATE TABLE IF NOT EXISTS scheduling_rules (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      min_rest_hours INTEGER NOT NULL DEFAULT 8,
      avoid_consecutive_shifts INTEGER NOT NULL DEFAULT 1,
      avoid_overnight_to_morning INTEGER NOT NULL DEFAULT 1,
      avoid_same_shift_next_day INTEGER NOT NULL DEFAULT 1,
      fairness_weight REAL NOT NULL DEFAULT 1.0,
      fairness_window_days INTEGER NOT NULL DEFAULT 7,
      separate_day_night_scores INTEGER NOT NULL DEFAULT 1,
      lunch_break_weight REAL NOT NULL DEFAULT 1.5,
      night_shift_weight REAL NOT NULL DEFAULT 2.5,
      max_shifts_per_day INTEGER NOT NULL DEFAULT 4,
      max_consecutive_days INTEGER NOT NULL DEFAULT 2,
      lunch_start_time TEXT NOT NULL DEFAULT '11:30',
      lunch_end_time TEXT NOT NULL DEFAULT '14:00',
      night_shift_start_time TEXT NOT NULL DEFAULT '22:00',
      night_shift_end_time TEXT NOT NULL DEFAULT '06:00',
      fairness_alert_threshold REAL NOT NULL DEFAULT 2.0,
      saturday_bonus_multiplier REAL NOT NULL DEFAULT 1.2,
      sunday_bonus_multiplier REAL NOT NULL DEFAULT 1.5,
      updated_at TEXT NOT NULL
    )
  ''';

  static List<String> get allTables => [
        createPersonnelTable,
        createPostsTable,
        createSchedulesTable,
        createSchedulePersonnelTable,
        createUnavailableTimesTable,
        createSchedulingRulesTable,
      ];

  static String get insertDefaultRules => '''
    INSERT OR IGNORE INTO scheduling_rules (id, updated_at)
    VALUES (1, datetime('now'))
  ''';

  static String get createIndexes => '''
    CREATE INDEX IF NOT EXISTS idx_schedules_date ON schedules(date);
    CREATE INDEX IF NOT EXISTS idx_schedules_post_id ON schedules(post_id);
    CREATE INDEX IF NOT EXISTS idx_unavailable_times_personnel_id ON unavailable_times(personnel_id);
    CREATE INDEX IF NOT EXISTS idx_schedule_personnel_personnel_id ON schedule_personnel(personnel_id);
  ''';
}