import 'dart:convert';
import 'package:http/http.dart' as http;

// Note: Replace with your actual Firebase Realtime Database URL
const String firebaseDbUrl = 'https://attendance-eb912-default-rtdb.asia-southeast1.firebasedatabase.app';

void main() async {
  print('Starting data load to $firebaseDbUrl...');

  // Target database structure:
  // /teachers/teacher1 {"id": "teacher1", "name": "Admin Teacher"}
  // /subjects/subj1 {"id": "subj1", "name": "Mobile App", "teacherId": "teacher1"}
  // /subjects/subj2 {"id": "subj2", "name": "Java", "teacherId": "teacher1"}
  // ...
  // /students/subj1/student1 {"id": "student1", "name": "Alice"}
  // ...

  try {
    // 1. Create Teacher
    await http.put(
      Uri.parse('$firebaseDbUrl/teachers/teacher1.json'),
      body: jsonEncode({
        "id": "teacher1",
        "username": "abinayaa.dev@gmail.com",
        "password": "password123", // very basic auth simulation
        "name": "Admin Teacher"
      }),
    );
    print('Teacher created.');

    // 2. Create Subjects
    Map<String, dynamic> subjects = {
      "subj1": {"id": "subj1", "name": "Mobile App", "teacherId": "teacher1"},
      "subj2": {"id": "subj2", "name": "Java", "teacherId": "teacher1"},
      "subj3": {"id": "subj3", "name": "C", "teacherId": "teacher1"},
      "subj4": {"id": "subj4", "name": "Product App", "teacherId": "teacher1"}
    };
    
    await http.put(
      Uri.parse('$firebaseDbUrl/subjects.json'),
      body: jsonEncode(subjects),
    );
    print('Subjects created.');

    // 3. Create Students (5 per subject)
    Map<String, dynamic> allStudents = {};
    
    for (var subjId in subjects.keys) {
      Map<String, dynamic> subjectStudents = {};
      for (int i = 1; i <= 5; i++) {
        String studentId = 's_${subjId}_$i';
        subjectStudents[studentId] = {
          "id": studentId,
          "name": "Student $i (${subjects[subjId]["name"]})"
        };
      }
      allStudents[subjId] = subjectStudents;
    }

    await http.put(
      Uri.parse('$firebaseDbUrl/students.json'),
      body: jsonEncode(allStudents),
    );
    print('Students created.');
    
    print('Data load complete!');
  } catch (e) {
    print('Error loading data: $e');
  }
}
