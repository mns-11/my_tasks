import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';

class DBHelper {
  static Database? _db;
  static final String _tableName = 'tasks';
  static final int _version = 2;

  // Initialize the database
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('tasks.db');
    return _db!;
  }

  // Initialize database
  static Future<void> initDb() async {
    await database; // This will call _initDB if database is null
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _version, // Use the class variable
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Upgrade database
  static Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add repeat column if it doesn't exist
      await db.execute('ALTER TABLE $_tableName ADD COLUMN repeat TEXT DEFAULT "لا يوجد تكرار"');
    }
  }

  // Create the database table
  static Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        color INTEGER NOT NULL,
        reminderInterval INTEGER,
        repeat TEXT DEFAULT "لا يوجد تكرار",
        isCompleted INTEGER NOT NULL
      )
    ''');
  }

  // Insert a new task
  static Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert(_tableName, task.toJson(), 
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get all tasks
  static Future<List<Task>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return List.generate(maps.length, (i) => Task.fromJson(maps[i]));
  }

  // Get tasks for a specific date
  static Future<List<Task>> getTasksByDate(DateTime date) async {
    final db = await database;
    final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'date = ?',
      whereArgs: [formattedDate],
      orderBy: 'startTime',
    );
    return List.generate(maps.length, (i) => Task.fromJson(maps[i]));
  }

  // Update task completion status
  static Future<int> updateTaskCompletion(String taskId, bool isCompleted) async {
    final db = await database;
    return await db.update(
      _tableName,
      {'isCompleted': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  // Update a task
  static Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      _tableName,
      task.toJson(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // Delete a task
  static Future<int> deleteTask(String id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete all tasks
  static Future<int> deleteAllTasks() async {
    final db = await database;
    return await db.delete(_tableName);
  }
}
