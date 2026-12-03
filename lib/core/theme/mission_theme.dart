import 'package:material_ui/material_ui.dart';

class MissionColors {
  static const canvas = Color(0xFF0C100E);
  static const surface = Color(0xFF151B17);
  static const surfaceRaised = Color(0xFF1B241E);
  static const surfaceSoft = Color(0xFF26332A);
  static const line = Color(0xFF2A362D);
  static const primary = Color(0xFFB7E477);
  static const primaryDeep = Color(0xFF6F9846);
  static const mint = Color(0xFF7ED5B1);
  static const amber = Color(0xFFE9B86C);
  static const red = Color(0xFFE47E76);
  static const text = Color(0xFFF1F4EF);
  static const muted = Color(0xFFABB6AB);
  static const dim = Color(0xFF748075);
}

class MissionTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: MissionColors.primary,
      brightness: Brightness.dark,
      surface: MissionColors.surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme.copyWith(
        primary: MissionColors.primary,
        secondary: MissionColors.mint,
        surface: MissionColors.surface,
        error: MissionColors.red,
      ),
      scaffoldBackgroundColor: MissionColors.canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: MissionColors.canvas,
        foregroundColor: MissionColors.text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: MissionColors.text,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: MissionColors.text,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
          height: 1.08,
        ),
        headlineMedium: TextStyle(
          color: MissionColors.text,
          fontSize: 23,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
          height: 1.12,
        ),
        titleLarge: TextStyle(
          color: MissionColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
        bodyLarge: TextStyle(color: MissionColors.text),
        bodyMedium: TextStyle(color: MissionColors.muted),
        bodySmall: TextStyle(color: MissionColors.dim),
      ),
      cardTheme: CardThemeData(
        color: MissionColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.zero,
      ),
      dividerColor: MissionColors.line,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MissionColors.surfaceRaised,
        contentTextStyle: const TextStyle(color: MissionColors.text),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MissionColors.surface,
        selectedColor: MissionColors.primary.withValues(alpha: 0.16),
        side: const BorderSide(color: MissionColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        labelStyle: const TextStyle(color: MissionColors.text),
      ),
    );
  }
}
