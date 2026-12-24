import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  // Brand colors
  static const Color navy = Color(0xFF102A43);
  static const Color blue = Color(0xFF1769AA);
  static const Color teal = Color(0xFF00A6A6);

  // Background and surface colors
  static const Color background = Color(0xFFF4F7FB);
  static const Color surface = Colors.white;
  static const Color inputBackground = Color(0xFFF7F9FC);
  static const Color border = Color(0xFFE1E8F0);

  // Common dimensions
  static const double cardRadius = 18;
  static const double inputRadius = 12;

  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(cardRadius),
  );

  static const BorderRadius inputBorderRadius = BorderRadius.all(
    Radius.circular(inputRadius),
  );

  static const ColorScheme colorScheme = ColorScheme.light(
    primary: blue,
    secondary: teal,
    surface: surface,
  );

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,

      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
      ),

      cardTheme: const CardThemeData(
        color: surface,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: cardBorderRadius),
      ),

      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: inputBackground,
        border: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: blue, width: 1.5),
        ),
      ),
    );
  }
}
