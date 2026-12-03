import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/activity_session.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Future<Database>? _databaseFuture;

  Future<Database> get database => _databaseFuture ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final base = await getDatabasesPath();
    return openDatabase(
      p.join(base, 'mission_uniform.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute("""CREATE TABLE activity_sessions (
          id TEXT PRIMARY KEY,
          activity_type TEXT NOT NULL,
          started_at INTEGER NOT NULL,
          ended_at INTEGER NOT NULL,
          duration_seconds INTEGER NOT NULL,
          distance_meters REAL NOT NULL,
          average_pace_seconds_per_km REAL,
          average_speed_kmh REAL,
          route_json TEXT NOT NULL DEFAULT '[]'
        )""");
        await db.execute("""CREATE TABLE daily_missions (
          id TEXT PRIMARY KEY,
          date_key TEXT NOT NULL,
          title TEXT NOT NULL,
          category TEXT NOT NULL,
          completed INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL
        )""");
        await db.execute("""CREATE TABLE quiz_attempts (
          id TEXT PRIMARY KEY,
          completed_at INTEGER NOT NULL,
          total_questions INTEGER NOT NULL,
          correct_count INTEGER NOT NULL,
          score_percent REAL NOT NULL
        )""");
        await db.execute("""CREATE TABLE app_settings (
          setting_key TEXT PRIMARY KEY,
          setting_value TEXT NOT NULL
        )""");
      },
    );
  }

  String dateKey([DateTime? date]) {
    final value = date ?? DateTime.now();
    return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
  }

  Future<void> saveActivity({
    required String id,
    required String type,
    required DateTime startedAt,
    required DateTime endedAt,
    required int durationSeconds,
    required double distanceMeters,
    required double? averagePaceSecondsPerKm,
    required double? averageSpeedKmh,
    required String routeJson,
  }) async {
    final db = await database;
    await db.insert('activity_sessions', {
      'id': id,
      'activity_type': type,
      'started_at': startedAt.millisecondsSinceEpoch,
      'ended_at': endedAt.millisecondsSinceEpoch,
      'duration_seconds': durationSeconds,
      'distance_meters': distanceMeters,
      'average_pace_seconds_per_km': averagePaceSecondsPerKm,
      'average_speed_kmh': averageSpeedKmh,
      'route_json': routeJson,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ActivitySession>> recentActivities({int limit = 20}) async {
    final db = await database;
    final rows = await db.query(
      'activity_sessions',
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return rows.map(ActivitySession.fromMap).toList();
  }

  Future<Map<String, double>> weeklyActivitySummary() async {
    final db = await database;
    final since = DateTime.now()
        .subtract(const Duration(days: 7))
        .millisecondsSinceEpoch;
    final rows = await db.query(
      'activity_sessions',
      where: 'started_at >= ?',
      whereArgs: [since],
    );
    var distance = 0.0;
    var seconds = 0.0;
    for (final row in rows) {
      distance += (row['distance_meters'] as num).toDouble();
      seconds += (row['duration_seconds'] as num).toDouble();
    }
    return {
      'distanceKm': distance / 1000,
      'durationHours': seconds / 3600,
      'sessions': rows.length.toDouble(),
    };
  }

  Future<void> ensureTodayMissions() async {
    final db = await database;
    final key = dateKey();
    await db.transaction((txn) async {
      final rows = await txn.query(
        'daily_missions',
        where: 'date_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isNotEmpty) return;
      final now = DateTime.now().microsecondsSinceEpoch;
      final defaults = [
        ('Prepare today\'s training session', 'FITNESS'),
        ('Complete one focused study block', 'STUDY'),
        ('Revise one difficult topic', 'REVISION'),
      ];
      for (var i = 0; i < defaults.length; i++) {
        await txn.insert('daily_missions', {
          'id': '$now-$i',
          'date_key': key,
          'title': defaults[i].$1,
          'category': defaults[i].$2,
          'completed': 0,
          'created_at': now,
        });
      }
    });
  }

  Future<List<Map<String, Object?>>> todayMissions() async {
    await ensureTodayMissions();
    final db = await database;
    return db.query(
      'daily_missions',
      where: 'date_key = ?',
      whereArgs: [dateKey()],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> toggleMission(String id, bool completed) async {
    final db = await database;
    await db.update(
      'daily_missions',
      {'completed': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addMission(String title, String category) async {
    final db = await database;
    final now = DateTime.now().microsecondsSinceEpoch;
    await db.insert('daily_missions', {
      'id': '$now-${title.hashCode}',
      'date_key': dateKey(),
      'title': title,
      'category': category,
      'completed': 0,
      'created_at': now,
    });
  }

  Future<void> saveQuizAttempt({
    required int total,
    required int correct,
  }) async {
    final db = await database;
    await db.insert('quiz_attempts', {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'completed_at': DateTime.now().millisecondsSinceEpoch,
      'total_questions': total,
      'correct_count': correct,
      'score_percent': total == 0 ? 0 : correct * 100 / total,
    });
  }

  Future<List<Map<String, Object?>>> recentQuizAttempts() async {
    final db = await database;
    return db.query('quiz_attempts', orderBy: 'completed_at DESC', limit: 10);
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      columns: ['setting_value'],
      where: 'setting_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['setting_value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('app_settings', {
      'setting_key': key,
      'setting_value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
