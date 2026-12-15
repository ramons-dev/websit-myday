import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_state.dart';

Future<void> showQuickAddSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _QuickAddSheet(),
  );
}

class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet();
  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  final _controller = TextEditingController();
  int _priority = 3;
  late DateTime _due;
  bool _hasTime = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _due = DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _dueLabel {
    final n = DateTime.now();
    final isToday = _due.year == n.year && _due.month == n.month && _due.day == n.day;
    final date = isToday ? 'Hari ini' : DateFormat('d MMM', 'id_ID').format(_due);
    return _hasTime ? '$date, ${DateFormat('HH:mm').format(_due)}' : date;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_hasTime ? _due : now),
      helpText: 'Pilih jam (batal = seharian)',
    );
    setState(() {
      _hasTime = time != null;
      _due = DateTime(date.year, date.month, date.day, time?.hour ?? 0, time?.minute ?? 0);
    });
  }

  Future<void> _submit() async {
    final title = _controller.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context
          .read<AppState>()
          .addTask(title: title, priority: _priority, due: _due, hasTime: _hasTime);
      nav.pop();
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menambah tugas')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tugas baru', style: t.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(hintText: 'Apa yang ingin kamu kerjakan?'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Prioritas
              PopupMenuButton<int>(
                tooltip: 'Prioritas',
                initialValue: _priority,
                onSelected: (v) => setState(() => _priority = v),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 1, child: _PrioItem(1, 'Tinggi')),
                  PopupMenuItem(value: 2, child: _PrioItem(2, 'Sedang')),
                  PopupMenuItem(value: 3, child: _PrioItem(3, 'Rendah')),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.flag_rounded, color: AppColors.priority(_priority)),
                ),
              ),
              // Kalender
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 6),
                      Text(_dueLabel, style: t.bodySmall),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              IconButton.filled(
                onPressed: _saving ? null : _submit,
                style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.arrow_upward_rounded, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrioItem extends StatelessWidget {
  final int p;
  final String label;
  const _PrioItem(this.p, this.label);
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(Icons.flag_rounded, color: AppColors.priority(p), size: 20),
        const SizedBox(width: 10),
        Text(label),
      ]);
}
