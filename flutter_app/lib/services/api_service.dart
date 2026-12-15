import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config.dart';
import '../models/task.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => message;
}

class ApiService {
  String? token;

  // Timeout panjang: server gratis (mis. Render) bisa butuh ~1 menit untuk "bangun".
  static const _timeout = Duration(seconds: 60);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? q]) =>
      Uri.parse('$apiBaseUrl$path').replace(queryParameters: q);

  dynamic _decode(http.Response r) {
    final body = r.body.isEmpty ? null : jsonDecode(r.body);
    if (r.statusCode >= 200 && r.statusCode < 300) return body;
    final msg = body is Map && body['error'] != null
        ? body['error'].toString()
        : 'Terjadi kesalahan (${r.statusCode})';
    throw ApiException(r.statusCode, msg);
  }

  Future<dynamic> _get(String path, [Map<String, String>? q]) async =>
      _decode(await http.get(_uri(path, q), headers: _headers).timeout(_timeout));

  Future<dynamic> _post(String path, Map<String, dynamic> body) async => _decode(
      await http.post(_uri(path), headers: _headers, body: jsonEncode(body)).timeout(_timeout));

  Future<dynamic> _patch(String path, Map<String, dynamic> body) async => _decode(
      await http.patch(_uri(path), headers: _headers, body: jsonEncode(body)).timeout(_timeout));

  Future<dynamic> _delete(String path) async =>
      _decode(await http.delete(_uri(path), headers: _headers).timeout(_timeout));

  // ----- Auth -----
  Future<Map<String, dynamic>> register(String name, String email, String password) async =>
      Map<String, dynamic>.from(
          await _post('/auth/register', {'name': name, 'email': email, 'password': password}));

  Future<Map<String, dynamic>> login(String email, String password) async =>
      Map<String, dynamic>.from(await _post('/auth/login', {'email': email, 'password': password}));

  // ----- Tasks -----
  Future<List<Task>> getTasks({DateTime? from, DateTime? to}) async {
    final q = <String, String>{
      if (from != null) 'from': from.toUtc().toIso8601String(),
      if (to != null) 'to': to.toUtc().toIso8601String(),
    };
    final list = await _get('/tasks', q.isEmpty ? null : q) as List;
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createTask({
    required String title,
    int priority = 3,
    DateTime? dueAt,
    bool dueHasTime = false,
    int? projectId,
  }) =>
      _post('/tasks', {
        'title': title,
        'priority': priority,
        'due_at': dueAt?.toUtc().toIso8601String(),
        'due_has_time': dueHasTime,
        'project_id': projectId,
      });

  Future<void> updateTask(int id, Map<String, dynamic> fields) => _patch('/tasks/$id', fields);
  Future<void> deleteTask(int id) => _delete('/tasks/$id');

  // ----- Projects -----
  Future<List<Project>> getProjects() async {
    final list = await _get('/projects') as List;
    return list.map((e) => Project.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createProject(String name, String color) =>
      _post('/projects', {'name': name, 'color': color});
  Future<void> deleteProject(int id) => _delete('/projects/$id');

  // ----- Stats -----
  Future<Stats> getStats() async =>
      Stats.fromJson(Map<String, dynamic>.from(await _get('/stats', {'tz': appTimeZone})));
}
