import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  bool initializing = true;
  String userName = '';
  String userEmail = '';
  String? error;

  List<Task> today = [];
  List<Task> dayTasks = [];
  List<Project> projects = [];
  Stats? stats;
  DateTime selectedDay = DateTime.now();

  bool get loggedIn => api.token != null;
  int get doneToday => today.where((t) => t.isDone).length;

  DateTime _startOf(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

  // ---------- Session ----------
  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    api.token = p.getString('token');
    userName = p.getString('name') ?? '';
    userEmail = p.getString('email') ?? '';
    if (loggedIn) await refreshAll();
    initializing = false;
    notifyListeners();
  }

  Future<void> authenticate({
    required bool register,
    required String email,
    required String password,
    String name = '',
  }) async {
    final res = register
        ? await api.register(name, email, password)
        : await api.login(email, password);
    api.token = res['token'] as String;
    userName = res['user']['name'] as String;
    userEmail = res['user']['email'] as String;
    final p = await SharedPreferences.getInstance();
    await p.setString('token', api.token!);
    await p.setString('name', userName);
    await p.setString('email', userEmail);
    await refreshAll();
    notifyListeners();
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.clear();
    api.token = null;
    today = [];
    dayTasks = [];
    projects = [];
    stats = null;
    notifyListeners();
  }

  // ---------- Loading ----------
  Future<void> refreshAll() async {
    try {
      await Future.wait([loadToday(), loadDay(selectedDay), loadProjects(), loadStats()]);
      error = null;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await logout();
      } else {
        error = e.message;
      }
    } catch (_) {
      error = 'Tidak dapat terhubung ke server';
    }
    notifyListeners();
  }

  Future<void> loadToday() async {
    final now = DateTime.now();
    today = await api.getTasks(from: _startOf(now), to: _nextDay(now));
    notifyListeners();
  }

  Future<void> loadDay(DateTime d) async {
    dayTasks = await api.getTasks(from: _startOf(d), to: _nextDay(d));
    notifyListeners();
  }

  Future<void> loadProjects() async {
    projects = await api.getProjects();
    notifyListeners();
  }

  Future<void> loadStats() async {
    stats = await api.getStats();
    notifyListeners();
  }

  Future<void> selectDay(DateTime d) async {
    selectedDay = d;
    notifyListeners();
    try {
      await loadDay(d);
    } catch (_) {}
  }

  // ---------- Actions ----------
  Future<void> toggleTask(Task t) async {
    final newVal = !t.isDone;
    t.isDone = newVal; // optimistic update
    notifyListeners();
    try {
      await api.updateTask(t.id, {'is_done': newVal});
      await Future.wait([loadToday(), loadDay(selectedDay), loadStats()]);
    } catch (_) {
      t.isDone = !newVal;
      error = 'Gagal memperbarui tugas';
      notifyListeners();
    }
  }

  Future<void> addTask({
    required String title,
    int priority = 3,
    DateTime? due,
    bool hasTime = false,
  }) async {
    await api.createTask(title: title, priority: priority, dueAt: due, dueHasTime: hasTime);
    await Future.wait([loadToday(), loadDay(selectedDay), loadStats()]);
  }

  Future<void> addProject(String name, String color) async {
    await api.createProject(name, color);
    await loadProjects();
  }

  Future<void> deleteProject(Project p) async {
    await api.deleteProject(p.id);
    await loadProjects();
  }
}
