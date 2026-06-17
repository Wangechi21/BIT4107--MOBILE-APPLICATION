// lib/services/database_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  // Singleton pattern — only one instance of DatabaseService exists
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Getter: opens DB if not already open
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialise and create the SQLite database file
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'students.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
      onOpen: (db) async {
        await _createUserTable(db);
        await _createStudentTable(db);
      },
    );
  }

  // Create tables on first launch
  Future<void> _createTables(Database db, int version) async {
    await _createUserTable(db);
    await _createStudentTable(db);
  }

  Future<void> _createUserTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        email     TEXT    NOT NULL UNIQUE,
        password  TEXT    NOT NULL,
        fullName  TEXT    NOT NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<void> _createStudentTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS students (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        name      TEXT    NOT NULL,
        email     TEXT    NOT NULL UNIQUE,
        reg_number TEXT   NOT NULL UNIQUE,
        course    TEXT    NOT NULL,
        year      TEXT    NOT NULL
      )
    ''');
  }

  // ── CRUD Operations ──────────────────────────────────────────────

  /// INSERT a new student; returns the new row id
  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert(
      'students',
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// SELECT all students
  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'name ASC');
    return maps.map((m) => Student.fromMap(m)).toList();
  }

  /// SELECT one student by id
  Future<Student?> getStudentById(int id) async {
    final db = await database;
    final maps = await db.query('students', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Student.fromMap(maps.first);
  }

  /// SEARCH students by name or reg number
  Future<List<Student>> searchStudents(String query) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'name LIKE ? OR reg_number LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((m) => Student.fromMap(m)).toList();
  }

  /// UPDATE an existing student record
  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  /// DELETE a student by id
  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  /// COUNT total students
  Future<int> getStudentCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ── USER CRUD OPERATIONS ─────────────────────────────────────────

  /// REGISTER a new user account
  Future<int> registerUser(
      String email, String password, String fullName) async {
    final db = await database;
    return await db.insert(
      'users',
      {
        'email': email.trim(),
        'password': password, // In production, hash this!
        'fullName': fullName.trim(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// GET user by email (for login)
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
    );
    return result.isNotEmpty ? result.first : null;
  }

  /// CHECK if email exists
  Future<bool> emailExists(String email) async {
    final user = await getUserByEmail(email);
    return user != null;
  }

  /// GET all users (for admin purposes)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users', orderBy: 'fullName ASC');
  }

  /// DELETE a user account
  Future<int> deleteUser(int userId) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
