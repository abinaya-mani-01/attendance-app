class Teacher {
  final String id;
  final String username;
  final String name;

  Teacher({required this.id, required this.username, required this.name});

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'],
      username: json['username'],
      name: json['name'],
    );
  }
}
