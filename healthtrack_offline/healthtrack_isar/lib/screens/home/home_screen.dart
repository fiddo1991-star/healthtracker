import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dashboard_screen.dart';
import '../vitals/vitals_history_screen.dart';
import '../medication/medication_screen.dart';
import '../settings/settings_screen.dart';
import '../../providers/theme_provider.dart';
import '../../utils/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  static const _pages = [
    DashboardScreen(),
    VitalsHistoryScreen(),
    MedicationScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeId = ref.watch(themeProvider);
    final accentColor = AppTheme.accent(themeId);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) {
          if (i == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
            return;
          }
          setState(() => _currentIndex = i);
        },
        indicatorColor: accentColor.withOpacity(0.15),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: accentColor),
            label: 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(Icons.monitor_heart_rounded, color: accentColor),
            label: 'History',
          ),
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication_rounded, color: accentColor),
            label: 'Medicines',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded, color: accentColor),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
