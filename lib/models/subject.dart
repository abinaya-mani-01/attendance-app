class Subject {
  final String id;
  final String name;
  final String teacherId;
  final String batch;
  final List<int> scheduleDays;

  Subject({
    required this.id, 
    required this.name, 
    required this.teacherId,
    required this.batch,
    required this.scheduleDays,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      teacherId: json['teacherId'] ?? '',
      batch: json['batch'] ?? 'All Students',
      scheduleDays: json['scheduleDays'] != null ? List<int>.from(json['scheduleDays']) : [],
    );
  }
}
