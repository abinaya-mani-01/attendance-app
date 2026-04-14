class Student {
  final String id;
  final String name;
  bool isPresent; // Used locally for state management in the UI

  Student({required this.id, required this.name, this.isPresent = true});

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      name: json['name'],
      isPresent: true, // App UI defaults to true
    );
  }
}
