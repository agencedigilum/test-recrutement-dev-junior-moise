// lib/services/task_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

/// URL de base de l'API Laravel.
/// Utiliser 10.0.2.2 pour l'émulateur Android (= localhost de la machine hôte).
/// Remplacer par l'IP LAN pour un appareil physique.
const String _baseUrl = 'http://10.0.2.2:8000/api';

class TaskService {
  final http.Client _client;

  TaskService({http.Client? client}) : _client = client ?? http.Client();

  /// Gestion centralisée des erreurs
  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      final body = jsonDecode(res.body);
      throw Exception(body['message'] ?? 'Erreur HTTP ${res.statusCode}');
    }
  }

  /// GET /tasks — Retourne toutes les tâches
  Future<List<Task>> getAll() async {
    final res = await _client.get(Uri.parse('$_baseUrl/tasks'));
    _check(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>;
    return data.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /tasks — Crée une tâche
  Future<Task> create(String title) async {
    final res = await _client.post(
      Uri.parse('$_baseUrl/tasks'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'title': title}),
    );
    _check(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return Task.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// PUT /tasks/:id — Bascule le statut
  Future<Task> toggle(int id) async {
    final res = await _client.put(
      Uri.parse('$_baseUrl/tasks/$id'),
      headers: {'Content-Type': 'application/json'},
    );
    _check(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return Task.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// DELETE /tasks/:id — Supprime une tâche
  Future<void> delete(int id) async {
    final res = await _client.delete(Uri.parse('$_baseUrl/tasks/$id'));
    _check(res);
  }
}
