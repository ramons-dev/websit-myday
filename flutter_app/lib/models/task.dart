import 'package:intl/intl.dart';

class Task {
  final int id;
  String title;
  int priority; // 1 merah, 2 kuning, 3 biru
  DateTime? dueAt;
  bool dueHasTime;
  bool isDone;
  int? projectId;

  Task({
    required this.id,
    required this.title,
    this.priority = 3,
    this.dueAt,
    this.dueHasTime = false,
    this.isDone = false,
    this.projectId,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as int,
        title: j['title'] as String,
        priority: (j['priority'] as num?)?.toInt() ?? 3,
        dueAt: j['due_at'] == null ? null : DateTime.parse(j['due_at'] as String).toLocal(),
        dueHasTime: j['due_has_time'] as bool? ?? false,
        isDone: j['is_done'] as bool? ?? false,
        projectId: j['project_id'] as int?,
      );

  /// Teks caption di bawah judul tugas.
  String get dueLabel {
    if (dueAt == null) return 'Tanpa tenggat';
    return dueHasTime ? DateFormat('HH:mm').format(dueAt!) : 'Seharian';
  }
}

class Project {
  final int id;
  final String name;
  final String color;
  final int openCount;

  Project({required this.id, required this.name, required this.color, this.openCount = 0});

  factory Project.fromJson(Map<String, dynamic> j) => Project(
        id: j['id'] as int,
        name: j['name'] as String,
        color: j['color'] as String? ?? '#4F46E5',
        openCount: (j['open_count'] as num?)?.toInt() ?? 0,
      );
}

class DayCount {
  final String day; // YYYY-MM-DD
  final int count;
  DayCount(this.day, this.count);
}

class Stats {
  final int total;
  final int done;
  final List<DayCount> last7;
  Stats({required this.total, required this.done, required this.last7});

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        total: (j['total'] as num).toInt(),
        done: (j['done'] as num).toInt(),
        last7: (j['last7'] as List)
            .map((e) => DayCount(e['day'] as String, (e['count'] as num).toInt()))
            .toList(),
      );
}
