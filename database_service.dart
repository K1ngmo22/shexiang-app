import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/patient_record.dart';

/// 数据库服务类
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('shexiang.db');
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

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE patient_records (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        gender TEXT NOT NULL,
        age INTEGER NOT NULL,
        imagePath TEXT NOT NULL,
        createTime INTEGER NOT NULL,
        notes TEXT
      )
    ''');
  }

  /// 插入患者记录
  Future<void> insertRecord(PatientRecord record) async {
    final db = await database;
    await db.insert(
      'patient_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 获取所有患者记录
  Future<List<PatientRecord>> getAllRecords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'patient_records',
      orderBy: 'createTime DESC',
    );
    return List.generate(maps.length, (i) => PatientRecord.fromMap(maps[i]));
  }

  /// 根据ID获取记录
  Future<PatientRecord?> getRecord(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'patient_records',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return PatientRecord.fromMap(maps.first);
  }

  /// 更新患者记录
  Future<void> updateRecord(PatientRecord record) async {
    final db = await database;
    await db.update(
      'patient_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  /// 删除患者记录
  Future<void> deleteRecord(String id) async {
    final db = await database;
    await db.delete(
      'patient_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 关闭数据库
  Future close() async {
    final db = await database;
    db.close();
  }
}
