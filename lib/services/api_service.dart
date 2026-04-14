import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/teacher.dart';
import '../models/subject.dart';
import '../models/student.dart';

class ApiService {
  // Base URL for the Firebase Realtime Database
  static const String baseUrl = 'https://attendance-eb912-default-rtdb.asia-southeast1.firebasedatabase.app';

  /// Authenticate admin with simple username/password using a GET request
  /// Returns a boolean indicating success
  Future<bool> loginAdmin(String username, String password) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/admins.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        for (var entry in data.entries) {
          final adminData = entry.value;
          if (adminData['username'] == username && adminData['password'] == password) {
            return true;
          }
        }
      }
    } catch (e) {
      print('Admin login error: $e');
    }
    return false;
  }

  /// Authenticate teacher with simple username/password using a GET request
  /// Returns the Teacher object if successful, null otherwise
  Future<Teacher?> loginTeacher(String username, String password) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teachers.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        for (var entry in data.entries) {
          final teacherData = entry.value;
          if (teacherData['username'] == username && teacherData['password'] == password) {
            return Teacher.fromJson(teacherData);
          }
        }
      }
    } catch (e) {
      print('Login error: $e');
    }
    return null;
  }

  /// Fetch subjects assigned to the specific teacher
  Future<List<Subject>> getSubjects(String teacherId) async {
    List<Subject> subjects = [];
    try {
      final response = await http.get(Uri.parse('$baseUrl/subjects.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        data.forEach((key, value) {
          if (value['teacherId'] == teacherId) {
            subjects.add(Subject.fromJson(value));
          }
        });
      }
    } catch (e) {
      print('Fetch subjects error: $e');
    }
    return subjects;
  }

  /// Fetch all subjects (for admin dashboard)
  Future<List<Subject>> getAllSubjects() async {
    List<Subject> subjects = [];
    try {
      final response = await http.get(Uri.parse('$baseUrl/subjects.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        data.forEach((key, value) {
          subjects.add(Subject.fromJson(value));
        });
      }
    } catch (e) {
      print('Fetch all subjects error: $e');
    }
    return subjects;
  }

  /// Fetch 5 students mapped to the given subject
  Future<List<Student>> getStudents(String subjectId) async {
    List<Student> students = [];
    try {
      final response = await http.get(Uri.parse('$baseUrl/students/$subjectId.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        data.forEach((key, value) {
          students.add(Student.fromJson(value));
        });
      }
    } catch (e) {
      print('Fetch students error: $e');
    }
    return students;
  }

  /// Submit an attendance list for a specific subject and date
  Future<bool> submitAttendance(
    String subjectId, 
    String date, 
    List<Student> students
  ) async {
    try {
      // Structure: /attendance/subjectId/date/studentId: {isPresent: true/false}
      final Map<String, dynamic> attendanceData = {};
      for (var student in students) {
        attendanceData[student.id] = student.isPresent;
      }
      
      final response = await http.put(
        Uri.parse('$baseUrl/attendance/$subjectId/$date.json'),
        body: jsonEncode(attendanceData),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Submit attendance error: $e');
      return false;
    }
  }

  /// Fetch a list of dates for which attendance has been marked for a given subject
  Future<List<String>> getMarkedDates(String subjectId) async {
    List<String> dates = [];
    try {
      final response = await http.get(Uri.parse('$baseUrl/attendance/$subjectId.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        data.forEach((key, value) {
          dates.add(key); // The keys are the 'yyyy-MM-dd' formatted dates
        });
      }
    } catch (e) {
      print('Fetch marked dates error: $e');
    }
    return dates;
  }
}
