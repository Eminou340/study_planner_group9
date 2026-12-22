import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Group 9 - Phase 5 SQLite persistence layer
// 26502/2024, 26398/2024, 27133/2024

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  static const String _dbName = 'goals.db';
  static const String _tableName = 'goals';

  Future<Database> initDatabase() async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT NOT NULL,
            hours INTEGER NOT NULL,
            done INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );

    return _database!;
  }

  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final db = await initDatabase();
    final row = {
      'subject': goal['subject'] as String,
      'hours': goal['hours'] as int,
      'done': (goal['done'] == true || goal['done'] == 1) ? 1 : 0,
    };
    return db.insert(_tableName, row);
  }

  Future<List<Map<String, dynamic>>> getGoals() async {
    final db = await initDatabase();
    final rows = await db.query(_tableName, orderBy: 'id DESC');
    return rows
        .map(
          (row) => {
            'id': row['id'] as int,
            'subject': row['subject'] as String,
            'hours': row['hours'] as int,
            'done': (row['done'] as int) == 1,
          },
        )
        .toList();
  }

  Future<int> updateGoal(int id, bool done) async {
    final db = await initDatabase();
    return db.update(
      _tableName,
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteGoal(int id) async {
    final db = await initDatabase();
    return db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}