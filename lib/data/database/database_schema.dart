class DatabaseSchema {
  DatabaseSchema._();

  static const String tableFacilityInfo = 'facility_info';
  static const String tableOfficeBearers = 'office_bearers';
  static const String tableMembers = 'members';
  static const String tableHolidays = 'holidays';
  static const String tableCalendarEvents = 'calendar_events';
  static const String tableFacilityCategories = 'facility_categories';
  static const String tableOtherFacilities = 'other_facilities';

  static const List<String> createTableStatements = [
    '''
    CREATE TABLE $tableFacilityInfo (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      photo_path TEXT,
      description TEXT NOT NULL,
      address TEXT,
      contact_info TEXT,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tableOfficeBearers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      role TEXT NOT NULL,
      name TEXT NOT NULL,
      mobile TEXT NOT NULL,
      email TEXT NOT NULL,
      photo_path TEXT,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tableMembers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      full_name TEXT NOT NULL,
      mobile TEXT NOT NULL,
      email TEXT NOT NULL,
      photo_path TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tableHolidays (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      date TEXT NOT NULL,
      year INTEGER NOT NULL,
      month INTEGER NOT NULL,
      description TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tableCalendarEvents (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      date TEXT NOT NULL,
      time TEXT NOT NULL,
      description TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tableFacilityCategories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      is_default INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tableOtherFacilities (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      photo_path TEXT,
      description TEXT NOT NULL,
      location TEXT,
      contact_person TEXT,
      contact_number TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (category_id) REFERENCES $tableFacilityCategories(id) ON DELETE RESTRICT
    )
    ''',
  ];

  static const List<String> createIndexStatements = [
    'CREATE INDEX idx_office_bearers_role ON $tableOfficeBearers(role)',
    'CREATE INDEX idx_members_name ON $tableMembers(full_name)',
    'CREATE INDEX idx_holidays_year_month ON $tableHolidays(year, month)',
    'CREATE INDEX idx_holidays_date ON $tableHolidays(date)',
    'CREATE INDEX idx_events_date ON $tableCalendarEvents(date)',
    'CREATE INDEX idx_other_facilities_category ON $tableOtherFacilities(category_id)',
    'CREATE INDEX idx_other_facilities_name ON $tableOtherFacilities(name)',
  ];

  static const List<String> defaultCategories = [
    'Meeting Room',
    'Guest House',
    'Sports Facility',
    'Library',
    'Community Hall',
    'Medical Facility',
    'Parking Facility',
  ];
}
