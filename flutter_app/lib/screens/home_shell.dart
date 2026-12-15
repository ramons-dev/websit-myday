import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/quick_add_sheet.dart';
import 'calendar_screen.dart';
import 'my_day_screen.dart';
import 'profile_screen.dart';
import 'projects_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    MyDayScreen(),
    CalendarScreen(),
    ProjectsScreen(),
    ProfileScreen(),
  ];

  Widget _navItem(int i, IconData icon, IconData activeIcon, String label) {
    final selected = _index == i;
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _index = i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? activeIcon : icon, color: color),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showQuickAddSheet(context),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // BottomAppBar dipakai agar FAB bisa "docked" dengan lekukan (notch).
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: EdgeInsets.zero,
        height: 64,
        child: Row(
          children: [
            _navItem(0, Icons.wb_sunny_outlined, Icons.wb_sunny_rounded, 'My Day'),
            _navItem(1, Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Kalender'),
            const SizedBox(width: 72), // ruang untuk FAB
            _navItem(2, Icons.folder_outlined, Icons.folder_rounded, 'Proyek'),
            _navItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
          ],
        ),
      ),
    );
  }
}
