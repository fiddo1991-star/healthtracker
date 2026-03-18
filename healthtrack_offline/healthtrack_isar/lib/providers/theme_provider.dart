import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_theme.dart';

const _kThemeKey = 'selected_theme';

// ── Theme Notifier ─────────────────────────────────────────────────────────

class ThemeNotifier extends Notifier<AppThemeId> {
  @override
  AppThemeId build() {
    _loadSaved();
    return AppThemeId.dark; // default until loaded
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kThemeKey);
    if (saved != null) {
      final match = AppThemeId.values.where((e) => e.name == saved);
      if (match.isNotEmpty) state = match.first;
    }
  }

  Future<void> setTheme(AppThemeId id) async {
    state = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeKey, id.name);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, AppThemeId>(
  ThemeNotifier.new,
);
