import 'package:material_ui/material_ui.dart';

class MakamColors {
  static const Color bg = Color.fromRGBO(20, 20, 26, 1.0);
  static const Color surface = Color.fromRGBO(30, 30, 38, 1.0);
  static const Color sand = Color.fromRGBO(232, 213, 176, 1.0);
  static const Color sandDim = Color.fromRGBO(232, 213, 176, 0.45);
  static const Color gold = Color.fromRGBO(199, 158, 87, 1.0);
  static const Color goldDim = Color.fromRGBO(199, 158, 87, 0.18);
  static const Color white = Colors.white;
}

class MakamTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MakamColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: MakamColors.gold,
        secondary: MakamColors.sand,
        surface: MakamColors.surface,
        onPrimary: MakamColors.bg,
        onSurface: MakamColors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MakamColors.bg,
        foregroundColor: MakamColors.sand,
        elevation: 0,
        centerTitle: true,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: MakamColors.bg,
        selectedItemColor: MakamColors.gold,
        unselectedItemColor: Color.fromRGBO(232, 213, 176, 0.40),
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        hintStyle: const TextStyle(color: MakamColors.sandDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: MakamColors.gold.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: MakamColors.gold.withValues(alpha: 0.20)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MakamColors.gold),
        ),
      ),
      useMaterial3: true,
    );
  }
}
