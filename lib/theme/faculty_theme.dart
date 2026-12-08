import 'package:flutter/material.dart';

class FacultyTheme {
  // Paletă Light (Albastru UNITBV)
  static const Color primaryNavy = Color(0xFF0F2C59);
  static const Color secondaryBlue = Color(0xFF1D5D9B);
  static const Color accentGold = Color(0xFFD97706);
  static const Color surfaceBg = Color(0xFFF4F6F9);

  // Paletă Dark (Negru + Gri + Portocaliu)
  static const Color darkBg = Color(0xFF101114);
  static const Color darkCard = Color(0xFF1C1E24);
  static const Color darkSurface = Color(0xFF262932);
  static const Color darkBorder = Color(0xFF343844);
  static const Color darkOrange = Color(0xFFFF7A1A);
  static const Color darkOrangeSoft = Color(0xFFFF9843);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryNavy,
        brightness: Brightness.light,
        primary: primaryNavy,
        secondary: secondaryBlue,
      ),
      scaffoldBackgroundColor: surfaceBg,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: primaryNavy.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primaryNavy);
          }
          return IconThemeData(color: Colors.grey.shade700);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: primaryNavy,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return TextStyle(color: Colors.grey.shade700, fontSize: 12);
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: darkOrange,
        onPrimary: Color(0xFF141414),
        secondary: darkOrangeSoft,
        onSecondary: Color(0xFF141414),
        surface: darkCard,
        onSurface: Color(0xFFF3F4F6),
        outline: darkBorder,
      ),
      scaffoldBackgroundColor: darkBg,
      cardColor: darkCard,
      dividerColor: darkBorder,
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkOrange, width: 1.6),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF16181D),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF16181D),
        indicatorColor: darkOrange.withValues(alpha: 0.2),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: darkOrange);
          }
          return const IconThemeData(color: Color(0xFF9CA3AF));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: darkOrange,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12);
        }),
      ),
    );
  }
}