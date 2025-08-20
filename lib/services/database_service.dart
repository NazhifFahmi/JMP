import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kampus_database.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Drop old table and create new one with updated structure
      await db.execute('DROP TABLE IF EXISTS students');
      await _createTables(db, newVersion);
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nim TEXT NOT NULL,
        name TEXT NOT NULL,
        birthDate INTEGER NOT NULL,
        gender TEXT NOT NULL,
        address TEXT NOT NULL,
        createdAt INTEGER NOT NULL
      )
    ''');
    print('Created students table successfully'); // Debug log
  }

  // CRUD Operations for Students
  Future<int> insertStudent(Student student) async {
    try {
      final db = await database;
      print('Inserting student: ${student.toMap()}'); // Debug log
      final result = await db.insert('students', student.toMap());
      print('Insert result: $result'); // Debug log
      return result;
    } catch (e) {
      print('Error inserting student: $e'); // Debug log
      rethrow;
    }
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'createdAt DESC');
    return maps.map((map) => Student.fromMap(map)).toList();
  }

  Future<Student?> getStudentById(int id) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
