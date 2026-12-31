import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const seed = Color(0xFFD32F2F);
  static const emergencyRed = Color(0xFFB71C1C);
  static const urgentAmber = Color(0xFFEF6C00);
  static const monitorGreen = Color(0xFF2E7D32);

  static const Map<String, Color> premiumSeeds = {
    'Crimson': Color(0xFFD32F2F),
    'Ocean': Color(0xFF0277BD),
    'Emerald': Color(0xFF2E7D32),
    'Royal': Color(0xFF6A1B9A),
  };

  static const _cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  );

  static final _inputDecoration = InputDecorationTheme(
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  static final _filledButtonTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    ),
  );

  static ThemeData lightFor(Color seedColor) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFDF7F7),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          scrolledUnderElevation: 0,
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: _cardShape,
        ),
        inputDecorationTheme: _inputDecoration,
        filledButtonTheme: _filledButtonTheme,
      );

  static ThemeData darkFor(Color seedColor) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF140E0E),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          scrolledUnderElevation: 0,
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: _cardShape,
        ),
        inputDecorationTheme: _inputDecoration,
        filledButtonTheme: _filledButtonTheme,
      );

  static ThemeData get light => lightFor(seed);

  static ThemeData get dark => darkFor(seed);
}
