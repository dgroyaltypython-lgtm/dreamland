import 'package:material_ui/material_ui.dart';

class DreamlandColors {
  static const navy = Color(0xFF081A30);
  static const navySoft = Color(0xFF102C4A);
  static const blue = Color(0xFF006BA6);
  static const cyan = Color(0xFF48CAE4);
  static const gold = Color(0xFFD4A373);
  static const goldLight = Color(0xFFE9C46A);
  static const cream = Color(0xFFFAEDCD);
  static const paper = Color(0xFFFFFCF6);
  static const coral = Color(0xFFBC4749);
  static const pink = Color(0xFFFFCAD4);
  static const rose = Color(0xFFFF758F);
  static const orange = Color(0xFFFCA311);
  static const ink = Color(0xFF172A3A);
  static const muted = Color(0xFF73808B);
}

ThemeData buildDreamlandTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: DreamlandColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: DreamlandColors.navy,
      primary: DreamlandColors.navy,
      secondary: DreamlandColors.gold,
      surface: DreamlandColors.paper,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: DreamlandColors.ink,
      displayColor: DreamlandColors.navy,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: DreamlandColors.paper,
      foregroundColor: DreamlandColors.navy,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.88),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: const TextStyle(color: DreamlandColors.muted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: DreamlandColors.navy.withValues(alpha: 0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: DreamlandColors.navy.withValues(alpha: 0.09)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: DreamlandColors.gold, width: 1.5),
      ),
    ),
  );
}
