import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Database helper for SQLite local storage
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('scoova.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Schools table
    await db.execute('''
      CREATE TABLE schools (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        city TEXT,
        country TEXT,
        latitude REAL,
        longitude REAL,
        average_rating REAL,
        reviews_count INTEGER DEFAULT 0,
        image_url TEXT,
        description TEXT,
        website TEXT,
        email TEXT,
        phone TEXT,
        programs TEXT,
        facilities TEXT,
        status TEXT DEFAULT 'active',
        created_at TEXT,
        updated_at TEXT,
        cached_at TEXT NOT NULL
      )
    ''');

    // Reviews table
    await db.execute('''
      CREATE TABLE reviews (
        id TEXT PRIMARY KEY,
        school_id TEXT,
        person_id TEXT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        overall_rating INTEGER NOT NULL,
        reviewer_type TEXT NOT NULL,
        review_form TEXT NOT NULL,
        academics_rating INTEGER,
        facilities_rating INTEGER,
        staff_rating INTEGER,
        value_rating INTEGER,
        pros TEXT,
        cons TEXT,
        would_recommend INTEGER,
        attendance_years TEXT,
        status TEXT DEFAULT 'pending',
        is_anonymous INTEGER DEFAULT 1,
        unlock_eligible INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        moderated_at TEXT,
        cached_at TEXT NOT NULL
      )
    ''');

    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        first_name TEXT,
        last_name TEXT,
        full_name TEXT,
        role TEXT NOT NULL,
        subscription_status TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        subscription TEXT,
        cached_at TEXT NOT NULL
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_schools_cached_at ON schools(cached_at)');
    await db.execute('CREATE INDEX idx_reviews_school_id ON reviews(school_id)');
    await db.execute('CREATE INDEX idx_reviews_person_id ON reviews(person_id)');
    await db.execute('CREATE INDEX idx_reviews_cached_at ON reviews(cached_at)');
  }

  /// Clear old cached data (older than specified days)
  Future<void> clearOldCache(int daysOld) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld)).toIso8601String();
    
    await db.delete(
      'schools',
      where: 'cached_at < ?',
      whereArgs: [cutoffDate],
    );
    
    await db.delete(
      'reviews',
      where: 'cached_at < ?',
      whereArgs: [cutoffDate],
    );
    
    await db.delete(
      'users',
      where: 'cached_at < ?',
      whereArgs: [cutoffDate],
    );
  }

  /// Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

