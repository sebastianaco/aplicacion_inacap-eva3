

class Evaluacion {
  String id;
  String? userId; // Opcional para compatibilidad
  String title;
  double? nota;
  DateTime? dueDate;
  bool isDone;

  Evaluacion({
    required this.id,
    this.userId,
    required this.title,
    this.nota,
    this.dueDate,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'nota': nota,
      'dueDate': dueDate?.toIso8601String(),
      'isDone': isDone,
    };
  }

  factory Evaluacion.fromMap(String id, Map<String, dynamic> map) {
    return Evaluacion(
      id: id,
      userId: map['userId'],
      title: map['title'],
      nota: map['nota']?.toDouble(),
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'])
          : null,
      isDone: map['isDone'] ?? false,
    );
  }
}
