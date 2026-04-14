import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = 'https://attendance-eb912-default-rtdb.asia-southeast1.firebasedatabase.app';

Future<void> main() async {
  print('Starting Firebase population...');

  // 1. Teachers
  final teachers = {
    't1': {
      'id': 't1',
      'username': 'suguna@school.com',
      'password': 'password123',
      'name': 'Suguna',
    },
    't2': {
      'id': 't2',
      'username': 'shanthi@school.com',
      'password': 'password123',
      'name': 'Shanthi',
    },
    't3': {
      'id': 't3',
      'username': 'malathi@school.com',
      'password': 'password123',
      'name': 'Malathi',
    },
  };
  await http.put(Uri.parse('$baseUrl/teachers.json'), body: jsonEncode(teachers));
  print('Teachers populated.');

  // 2. Admins
  final admins = {
    'admin1': {
      'id': 'admin1',
      'username': 'admin',
      'password': 'admin',
      'name': 'Administrator',
    }
  };
  await http.put(Uri.parse('$baseUrl/admins.json'), body: jsonEncode(admins));
  print('Admins populated.');

  // 3. Subjects
  // Suguna: Mobile App (Batch 1), Java (Batch 2)
  // Shanthi: Java (Batch 1)
  // Malathi: Mobile App (Batch 2), OS (All students)
  final subjects = {
    'sub1': {
      'id': 'sub1',
      'name': 'Mobile App',
      'teacherId': 't1',
      'batch': 'Batch 1',
      'scheduleDays': [1, 3, 5],
    },
    'sub2': {
      'id': 'sub2',
      'name': 'Java',
      'teacherId': 't1',
      'batch': 'Batch 2',
      'scheduleDays': [1, 3, 5],
    },
    'sub3': {
      'id': 'sub3',
      'name': 'Java',
      'teacherId': 't2',
      'batch': 'Batch 1',
      'scheduleDays': [1, 3, 5],
    },
    'sub4': {
      'id': 'sub4',
      'name': 'Mobile App',
      'teacherId': 't3',
      'batch': 'Batch 2',
      'scheduleDays': [1, 3, 5],
    },
    'sub5': {
      'id': 'sub5',
      'name': 'OS',
      'teacherId': 't3',
      'batch': 'All Students',
      'scheduleDays': [1, 3, 5],
    },
  };
  await http.put(Uri.parse('$baseUrl/subjects.json'), body: jsonEncode(subjects));
  print('Subjects populated.');

  // 4. Students for Subjects (5 students per subject)
  final students = {};
  for (var entry in subjects.entries) {
    var subjectId = entry.key;
    var batchInfo = entry.value['batch'];
    Map<String, dynamic> subjectStudents = {};
    for (int i = 1; i <= 5; i++) {
      String studentId = 'stu_${subjectId}_$i';
      subjectStudents[studentId] = {
        'id': studentId,
        'name': 'Student $i ($batchInfo)',
      };
    }
    students[subjectId] = subjectStudents;
  }
  await http.put(Uri.parse('$baseUrl/students.json'), body: jsonEncode(students));
  print('Students populated.');

  print('Finished Firebase population successfully!');
}
