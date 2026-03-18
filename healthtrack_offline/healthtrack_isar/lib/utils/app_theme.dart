import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const statusNormal   = Color(0xFF22C55E);
  static const statusWarning  = Color(0xFFF59E0B);
  static const statusCritical = Color(0xFFE24B4A);
}

enum AppThemeId { dark, light, amoled, ocean, sunset, forest, rose }

class AppTheme {
  AppTheme._();

  static ThemeData of(AppThemeId id) {
    switch (id) {
      case AppThemeId.dark:   return _dark;
      case AppThemeId.light:  return _light;
      case AppThemeId.amoled: return _amoled;
      case AppThemeId.ocean:  return _ocean;
      case AppThemeId.sunset: return _sunset;
      case AppThemeId.forest: return _forest;
      case AppThemeId.rose:   return _rose;
    }
  }

  static String label(AppThemeId id) => {
    AppThemeId.dark:   'Dark',
    AppThemeId.light:  'Light',
    AppThemeId.amoled: 'AMOLED',
    AppThemeId.ocean:  'Ocean',
    AppThemeId.sunset: 'Sunset',
    AppThemeId.forest: 'Forest',
    AppThemeId.rose:   'Rose',
  }[id]!;

  static String emoji(AppThemeId id) => {
    AppThemeId.dark:   '🌙',
    AppThemeId.light:  '☀️',
    AppThemeId.amoled: '⚫',
    AppThemeId.ocean:  '🌊',
    AppThemeId.sunset: '🌅',
    AppThemeId.forest: '🌿',
    AppThemeId.rose:   '🌸',
  }[id]!;

  static String description(AppThemeId id) => {
    AppThemeId.dark:   'Deep navy with purple accents',
    AppThemeId.light:  'Clean white with blue accents',
    AppThemeId.amoled: 'Pure black — saves OLED battery',
    AppThemeId.ocean:  'Deep teal blue palette',
    AppThemeId.sunset: 'Warm orange and amber tones',
    AppThemeId.forest: 'Rich greens, natural feel',
    AppThemeId.rose:   'Bold pink and magenta',
  }[id]!;

  static Color accent(AppThemeId id) => {
    AppThemeId.dark:   const Color(0xFF6C63FF),
    AppThemeId.light:  const Color(0xFF4F8EF7),
    AppThemeId.amoled: const Color(0xFFE040FB),
    AppThemeId.ocean:  const Color(0xFF00BCD4),
    AppThemeId.sunset: const Color(0xFFFF6B35),
    AppThemeId.forest: const Color(0xFF4CAF50),
    AppThemeId.rose:   const Color(0xFFE91E8C),
  }[id]!;

  static Color previewBg(AppThemeId id) => {
    AppThemeId.dark:   const Color(0xFF0D0E15),
    AppThemeId.light:  const Color(0xFFEEF2F8),
    AppThemeId.amoled: const Color(0xFF000000),
    AppThemeId.ocean:  const Color(0xFF061722),
    AppThemeId.sunset: const Color(0xFF1A0A05),
    AppThemeId.forest: const Color(0xFF070F08),
    AppThemeId.rose:   const Color(0xFF120A10),
  }[id]!;

  static ThemeData _build({
    required Brightness brightness,
    required Color seed,
    required Color scaffold,
    required Color surface,
    required Color appBar,
    required Color bottomNav,
    required Color primary,
    required Color onPrimary,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        surface: surface,
        background: scaffold,
      ),
      scaffoldBackgroundColor: scaffold,
      textTheme: TextTheme(
        displayLarge:   TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: textPrimary),
        headlineLarge:  TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: textPrimary),
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: textPrimary),
        titleLarge:     TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: textPrimary),
        bodyLarge:      TextStyle(fontSize: 18, color: textPrimary),
        bodyMedium:     TextStyle(fontSize: 16, color: textPrimary),
        bodySmall:      TextStyle(fontSize: 14, color: textSecondary),
        labelLarge:     TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 54),
          backgroundColor: primary,
          foregroundColor: onPrimary,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        labelStyle: TextStyle(fontSize: 16, color: textSecondary),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.5)),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.07)
                : Colors.black.withOpacity(0.07),
          ),
        ),
        color: surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bottomNav,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary.withOpacity(0.4),
        selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        elevation: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith(
          (s) => s.contains(MaterialState.selected) ? onPrimary : Colors.white,
        ),
        trackColor: MaterialStateProperty.resolveWith(
          (s) => s.contains(MaterialState.selected)
              ? primary
              : Colors.grey.withOpacity(0.3),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark
            ? Colors.white.withOpacity(0.07)
            : Colors.black.withOpacity(0.07),
        thickness: 1,
      ),
    );
  }

  static final _dark = _build(
    brightness: Brightness.dark,
    seed: const Color(0xFF6C63FF),
    scaffold: const Color(0xFF0D0E15),
    surface: const Color(0xFF1C1D26),
    appBar: const Color(0xFF14151C),
    bottomNav: const Color(0xFF14151C),
    primary: const Color(0xFF6C63FF),
    onPrimary: Colors.white,
    textPrimary: Colors.white,
    textSecondary: const Color(0xFF9CA3AF),
  );

  static final _light = _build(
    brightness: Brightness.light,
    seed: const Color(0xFF4F8EF7),
    scaffold: const Color(0xFFEEF2F8),
    surface: Colors.white,
    appBar: Colors.white,
    bottomNav: Colors.white,
    primary: const Color(0xFF4F8EF7),
    onPrimary: Colors.white,
    textPrimary: const Color(0xFF1A1A2E),
    textSecondary: const Color(0xFF6B7280),
  );

  static final _amoled = _build(
    brightness: Brightness.dark,
    seed: const Color(0xFFE040FB),
    scaffold: Colors.black,
    surface: const Color(0xFF0D0D0D),
    appBar: Colors.black,
    bottomNav: Colors.black,
    primary: const Color(0xFFE040FB),
    onPrimary: Colors.white,
    textPrimary: Colors.white,
    textSecondary: const Color(0xFF9CA3AF),
  );

  static final _ocean = _build(
    brightness: Brightness.dark,
    seed: const Color(0xFF00BCD4),
    scaffold: const Color(0xFF061722),
    surface: const Color(0xFF0F2A3D),
    appBar: const Color(0xFF0C2233),
    bottomNav: const Color(0xFF0C2233),
    primary: const Color(0xFF00BCD4),
    onPrimary: Colors.white,
    textPrimary: const Color(0xFFE0F7FA),
    textSecondary: const Color(0xFF80DEEA),
  );

  static final _sunset = _build(
    brightness: Brightness.dark,
    seed: const Color(0xFFFF6B35),
    scaffold: const Color(0xFF1A0A05),
    surface: const Color(0xFF2C1510),
    appBar: const Color(0xFF241208),
    bottomNav: const Color(0xFF241208),
    primary: const Color(0xFFFF6B35),
    onPrimary: Colors.white,
    textPrimary: const Color(0xFFFFF3E0),
    textSecondary: const Color(0xFFFFAB91),
  );

  static final _forest = _build(
    brightness: Brightness.dark,
    seed: const Color(0xFF4CAF50),
    scaffold: const Color(0xFF070F08),
    surface: const Color(0xFF111F13),
    appBar: const Color(0xFF0D1A0F),
    bottomNav: const Color(0xFF0D1A0F),
    primary: const Color(0xFF4CAF50),
    onPrimary: Colors.white,
    textPrimary: const Color(0xFFE8F5E9),
    textSecondary: const Color(0xFF81C784),
  );

  static final _rose = _build(
    brightness: Brightness.dark,
    seed: const Color(0xFFE91E8C),
    scaffold: const Color(0xFF120A10),
    surface: const Color(0xFF271020),
    appBar: const Color(0xFF1E0F1A),
    bottomNav: const Color(0xFF1E0F1A),
    primary: const Color(0xFFE91E8C),
    onPrimary: Colors.white,
    textPrimary: const Color(0xFFFCE4EC),
    textSecondary: const Color(0xFFF48FB1),
  );
}
