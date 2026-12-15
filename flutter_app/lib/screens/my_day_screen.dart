import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_state.dart';
import '../widgets/task_tile.dart';

class MyDayScreen extends StatelessWidget {
  const MyDayScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = Theme.of(context).textTheme;
    final total = s.today.length;
    final done = s.doneToday;
    final progress = total == 0 ? 0.0 : done / total;
    final firstName = s.userName.split(' ').first;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: s.refreshAll,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            // ----- Header -----
            Text('${_greeting()}, $firstName 👋', style: t.headlineMedium),
            const SizedBox(height: 4),
            Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now()), style: t.bodySmall),
            const SizedBox(height: 20),

            // ----- Progress -----
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progres hari ini', style: t.bodyMedium),
                      Text('$done/$total selesai',
                          style: t.bodySmall!.copyWith(
                              color: AppColors.primary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 400),
                      builder: (_, v, __) => LinearProgressIndicator(
                        value: v,
                        minHeight: 8,
                        backgroundColor: AppColors.border,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ----- Daftar tugas -----
            Text('Tugas hari ini', style: t.titleMedium),
            const SizedBox(height: 12),
            if (s.error != null && s.today.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text(s.error!, style: t.bodySmall)),
              )
            else if (s.today.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const Icon(Icons.task_alt_rounded, size: 48, color: AppColors.border),
                    const SizedBox(height: 8),
                    Text('Belum ada tugas. Tekan + untuk menambah.', style: t.bodySmall),
                  ],
                ),
              )
            else
              ...s.today.map((task) => TaskTile(task: task, onToggle: () => s.toggleTask(task))),
          ],
        ),
      ),
    );
  }
}
