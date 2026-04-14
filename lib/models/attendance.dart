class AttendanceRecord {
  final String id;
  final String studentId;
  final String date;
  final bool isPresent;

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.isPresent,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'date': date,
      'isPresent': isPresent,
    };
  }
}
