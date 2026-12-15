import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/task.dart';
import '../providers/app_state.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  static const _colors = ['#4F46E5', '#EF4444', '#F59E0B', '#10B981', '#3B82F6', '#EC4899'];

  Color _hex(String h) => Color(int.parse('FF${h.replaceFirst('#', '')}', radix: 16));

  Future<void> _addDialog(BuildContext context) async {
    final controller = TextEditingController();
    final state = context.read<AppState>();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Proyek baru'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nama proyek'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      final color = _colors[state.projects.length % _colors.length];
      await state.addProject(name, color);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Project p) async {
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus "${p.name}"?'),
        content: const Text('Tugas di dalam proyek tidak ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) await state.deleteProject(p);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = Theme.of(context).textTheme;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: s.loadProjects,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            Row(
              children: [
                Expanded(child: Text('Proyek', style: t.headlineMedium)),
                IconButton.filledTonal(
                  onPressed: () => _addDialog(context),
                  icon: const Icon(Icons.create_new_folder_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (s.projects.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('Belum ada proyek.', style: t.bodySmall)),
              )
            else
              ...s.projects.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ListTile(
                      onLongPress: () => _confirmDelete(context, p),
                      leading: Icon(Icons.folder_rounded, color: _hex(p.color), size: 28),
                      title: Text(p.name, style: t.bodyMedium),
                      subtitle: Text('${p.openCount} tugas aktif', style: t.bodySmall),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
