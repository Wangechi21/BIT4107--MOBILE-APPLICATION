// lib/models/student.dart

class Student {
  final int? id;
  final String name;
  final String email;
  final String regNumber;
  final String course;
  final String year;

  Student({
    this.id,
    required this.name,
    required this.email,
    required this.regNumber,
    required this.course,
    required this.year,
  });

  // Convert Student to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'reg_number': regNumber,
      'course': course,
      'year': year,
    };
  }

  // Create Student from Map (from SQLite)
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      regNumber: map['reg_number'],
      course: map['course'],
      year: map['year'],
    );
  }

  // Create a copy with updated fields
  Student copyWith({
    int? id,
    String? name,
    String? email,
    String? regNumber,
    String? course,
    String? year,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      regNumber: regNumber ?? this.regNumber,
      course: course ?? this.course,
      year: year ?? this.year,
    );
  }

  @override
  String toString() {
    return 'Student{id: $id, name: $name, email: $email, regNumber: $regNumber, course: $course, year: $year}';
  }
}
