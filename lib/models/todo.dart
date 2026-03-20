// lib/models/todo.dart

class Todo {
  final String id;
  String title;
  String note;
  bool isDone;
  final DateTime createdAt;

  Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.isDone = false,
    required this.createdAt,
  });

  // แปลงเป็น Map สำหรับบันทึกลง SharedPreferences
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
      };

  // แปลงจาก Map กลับมาเป็น Todo object
  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'],
        title: json['title'],
        note: json['note'] ?? '',
        isDone: json['isDone'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  Todo copyWith({
    String? title,
    String? note,
    bool? isDone,
  }) =>
      Todo(
        id: id,
        title: title ?? this.title,
        note: note ?? this.note,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt,
      );
}
