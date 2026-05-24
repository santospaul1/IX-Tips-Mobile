import 'package:flutter/material.dart';

// Colour palette mirroring the Django CSS variables
class AppColors {
  // Light
  static const lightBg = Color(0xFFF1F5F9);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE2E8F0);
  static const lightText = Color(0xFF0F172A);
  static const lightTextSecondary = Color(0xFF64748B);
  static const lightHover = Color(0xFFF8FAFC);

  // Dark
  static const darkBg = Color(0xFF0D1117);
  static const darkCard = Color(0xFF161B22);
  static const darkBorder = Color(0xFF30363D);
  static const darkText = Color(0xFFF0F0F0);
  static const darkTextSecondary = Color(0xFFB0B0C8);
  static const darkHover = Color(0xFF252540);

  // Brand
  static const blue = Color(0xFF3C91E6);
  static const lightBlue = Color(0xFFDBEAFD);
  static const green = Color(0xFF16A34A);
  static const greenBg = Color(0x2016A34A);
  static const red = Color(0xFFDC2626);
  static const redBg = Color(0x20DC2626);
  static const amber = Color(0xFFF59E0B);

  // Form dots
  static const formW = Color(0xFF16A34A);
  static const formD = Color(0xFFCA8A04);
  static const formL = Color(0xFFDC2626);
}

class AppTheme {
  static ThemeData light() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBg,
        colorScheme: ColorScheme.light(
          primary: AppColors.blue,
          surface: AppColors.lightCard,
          onSurface: AppColors.lightText,
        ),
        cardTheme: CardThemeData(
          color: AppColors.lightCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.lightBorder),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.lightCard,
          foregroundColor: AppColors.lightText,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.lightCard,
          indicatorColor: AppColors.lightBlue,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ),
        dividerTheme: const DividerThemeData(color: AppColors.lightBorder, space: 0),
        textTheme: const TextTheme(
          titleLarge: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(color: AppColors.lightText),
          bodySmall: TextStyle(color: AppColors.lightTextSecondary),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.lightCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.lightBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.lightBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.blue, width: 2),
          ),
        ),
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBg,
        colorScheme: ColorScheme.dark(
          primary: AppColors.blue,
          surface: AppColors.darkCard,
          onSurface: AppColors.darkText,
        ),
        cardTheme: CardThemeData(
          color: AppColors.darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.darkBorder),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkCard,
          foregroundColor: AppColors.darkText,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.darkCard,
          indicatorColor: Color(0xFF1A3A5C),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ),
        dividerTheme: const DividerThemeData(color: AppColors.darkBorder, space: 0),
        textTheme: const TextTheme(
          titleLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(color: AppColors.darkText),
          bodySmall: TextStyle(color: AppColors.darkTextSecondary),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.blue, width: 2),
          ),
        ),
      );
}
