import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../core/theme.dart';
import '../providers/app_state.dart';
import '../widgets/task_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focused = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text('Kalender', style: t.headlineMedium),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: TableCalendar(
              locale: 'id_ID',
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2100, 12, 31),
              focusedDay: _focused,
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarFormat: CalendarFormat.month,
              availableCalendarFormats: const {CalendarFormat.month: 'Bulan'},
              selectedDayPredicate: (d) => isSameDay(d, s.selectedDay),
              onDaySelected: (selected, focused) {
                setState(() => _focused = focused);
                s.selectDay(selected);
              },
              onPageChanged: (f) => _focused = f,
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: t.titleMedium!,
              ),
              calendarStyle: CalendarStyle(
                selectedDecoration:
                    const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                todayDecoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
                todayTextStyle: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(DateFormat('EEEE, d MMMM', 'id_ID').format(s.selectedDay), style: t.titleMedium),
          const SizedBox(height: 12),
          if (s.dayTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Tidak ada tugas di tanggal ini', style: t.bodySmall)),
            )
          else
            ...s.dayTasks.map((task) => TaskTile(task: task, onToggle: () => s.toggleTask(task))),
        ],
      ),
    );
  }
}
