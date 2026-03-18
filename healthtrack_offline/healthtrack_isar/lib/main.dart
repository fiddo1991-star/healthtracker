import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/profile/setup_screen.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local database
  await DatabaseService.instance.init();

  // Initialize notifications
  await NotificationService.instance.initialize();
  await NotificationService.instance.requestPermissions();

  runApp(const ProviderScope(child: HealthTrackApp()));
}

class HealthTrackApp extends ConsumerWidget {
  const HealthTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeId = ref.watch(themeProvider);
    return MaterialApp(
      title: 'HealthTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(themeId),
      home: const AppGate(),
    );
  }
}

/// Routes to SetupScreen on first launch, HomeScreen thereafter.
class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasProfile = ref.watch(hasProfileProvider);

    return hasProfile.when(
      data: (exists) => exists ? const HomeScreen() : const SetupScreen(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => const Scaffold(
        body: Center(child: Text('Failed to load. Please restart.')),
      ),
    );
  }
}
