
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'database_service.dart';
import '../models/student.dart';

class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  Future<List<Student>> fetchRemoteStudents() async {
    try {
      final uri = Uri.https('jsonplaceholder.typicode.com', '/users');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) {
        throw Exception('API returned status ${resp.statusCode}');
      }
      final List<dynamic> data = jsonDecode(resp.body) as List<dynamic>;
      final List<Student> students = data.map((u) {
        final id = u['id'] as int? ?? 0;
        final name = u['name'] as String? ?? 'Unknown';
        final email = u['email'] as String? ?? 'unknown@example.com';
        // Create demo regNumber/course/year from id
        final regNumber = 'REG${1000 + id}';
        final course = 'Course ${id % 4 + 1}';
        final year = 'Year ${id % 4 + 1}';
        return Student(
          name: name,
          email: email,
          regNumber: regNumber,
          course: course,
          year: year,
        );
      }).toList();
      return students;
    } catch (e) {
      rethrow;
    }
  }

  /// Sync remote students into local SQLite database.
  /// Inserts only if email/regNumber not already present.
  Future<Map<String, dynamic>> syncRemoteStudentsToLocal() async {
    final db = DatabaseService();
    try {
      final remote = await fetchRemoteStudents();
      final local = await db.getAllStudents();
      final existingEmails = local.map((s) => s.email.toLowerCase()).toSet();
      final existingRegs = local.map((s) => s.regNumber.toLowerCase()).toSet();

      int added = 0;
      for (final s in remote) {
        if (existingEmails.contains(s.email.toLowerCase()) ||
            existingRegs.contains(s.regNumber.toLowerCase())) {
          continue; // skip duplicates
        }
        try {
          await db.insertStudent(s);
          added++;
        } catch (_) {
          // ignore per-row errors and continue
        }
      }
      return {'success': true, 'added': added};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
