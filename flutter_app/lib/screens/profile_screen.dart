import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _stat(BuildContext context, String label, String value) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: t.titleMedium!.copyWith(color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(label, style: t.bodySmall),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = Theme.of(context).textTheme;
    final st = s.stats;
    final rate = (st == null || st.total == 0) ? 0 : (st.done * 100 / st.total).round();
    final maxCount = st == null || st.last7.isEmpty
        ? 1
        : st.last7.map((e) => e.count).reduce((a, b) => a > b ? a : b).clamp(1, 1 << 30);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text('Profil', style: t.headlineMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary,
                child: Text(
                  s.userName.isEmpty ? '?' : s.userName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.userName, style: t.titleMedium),
                    Text(s.userEmail, style: t.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Analitik', style: t.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              _stat(context, 'Selesai', '${st?.done ?? 0}'),
              const SizedBox(width: 10),
              _stat(context, 'Total tugas', '${st?.total ?? 0}'),
              const SizedBox(width: 10),
              _stat(context, 'Tingkat selesai', '$rate%'),
            ],
          ),
          const SizedBox(height: 16),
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
                Text('Tugas selesai 7 hari terakhir', style: t.bodyMedium),
                const SizedBox(height: 16),
                SizedBox(
                  height: 110,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final d in st?.last7 ?? [])
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('${d.count}', style: t.bodySmall),
                              const SizedBox(height: 4),
                              Container(
                                height: 6 + 60.0 * d.count / maxCount,
                                margin: const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: d.count == 0
                                      ? AppColors.border
                                      : AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(DateFormat('E', 'id_ID').format(DateTime.parse(d.day)),
                                  style: t.bodySmall),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Pengaturan', style: t.titleMedium),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.prioHigh),
              title: Text('Keluar', style: t.bodyMedium),
              onTap: () => context.read<AppState>().logout(),
            ),
          ),
        ],
      ),
    );
  }
}
