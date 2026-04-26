// lib/models/task.dart

class Task {
  final int id;
  final String title;
  final String statut; // 'Fait' ou 'Non fait'

  const Task({
    required this.id,
    required this.title,
    required this.statut,
  });

  bool get isDone => statut == 'Fait';

  /// Crée un Task depuis un Map JSON (réponse API)
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id:     json['id'] as int,
      title:  json['title'] as String,
      statut: json['statut'] as String,
    );
  }

  /// Retourne une copie avec les champs modifiés
  Task copyWith({String? statut}) {
    return Task(
      id:     id,
      title:  title,
      statut: statut ?? this.statut,
    );
  }
}
