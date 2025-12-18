// infrastructure/database/local_database.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static const _databaseName = 'car_expenses.db';
  static const _databaseVersion = 1;
  
  static LocalDatabase? _instance;
  Database? _db;
  
  LocalDatabase._internal();
  
  factory LocalDatabase() {
    _instance ??= LocalDatabase._internal();
    return _instance!;
  }
  
  Future<void> init() async {
    if (_db != null) return;
    
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);
    
    _db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // جدول السيارات
    await db.execute('''
      CREATE TABLE cars (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        model TEXT NOT NULL,
        year INTEGER NOT NULL,
        plate_number TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    
    // جدول المصروفات
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        car_id TEXT NOT NULL,
        type INTEGER NOT NULL,
        amount REAL NOT NULL,
        date INTEGER NOT NULL,
        recurrence INTEGER NOT NULL,
        notes TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (car_id) REFERENCES cars (id) ON DELETE CASCADE
      )
    ''');
    
    // فهارس للبحث السريع
    await db.execute('CREATE INDEX idx_expenses_car_id ON expenses(car_id)');
    await db.execute('CREATE INDEX idx_expenses_date ON expenses(date)');
  }
  
  Database get database {
    if (_db == null) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _db!;
  }
  
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
}