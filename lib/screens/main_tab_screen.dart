import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import 'habit_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  // Default to Prayer Times tab (index 1).
  int _selectedIndex = 1;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    final screens = <Widget>[
      const HabitScreen(),
      const PrayerTimesScreen(),
      const QiblaScreen(),
      SettingsScreen(
        onLocationSaved: () => setState(() => _selectedIndex = 1),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.checklist),
            label: lang.str(LK.tabHabits),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.nights_stay_outlined),
            label: lang.str(LK.tabPrayerTimes),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.explore_outlined),
            label: lang.str(LK.tabQibla),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: lang.str(LK.tabSettings),
          ),
        ],
      ),
    );
  }
}
