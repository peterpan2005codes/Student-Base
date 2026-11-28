import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String name;
  final String department;
  final String studentId;
  final String year;
  final String dob;
  final String email;
  final String phone;
  final Map<String, int> marks;

  Student({
    required this.name,
    required this.department,
    required this.studentId,
    required this.year,
    required this.dob,
    required this.email,
    required this.phone,
    this.marks = const {},
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'department': department,
      'studentId': studentId,
      'year': year,
      'dob': dob,
      'email': email,
      'phone': phone,
      'marks': marks,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
