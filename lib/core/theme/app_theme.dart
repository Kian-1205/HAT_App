import 'package:flutter/material.dart';
import '../constants/colors.dart';

class AppTheme {
  static const _font = 'MontserratAlternates';

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.lightCard,
        onSurface: AppColors.lightText,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: _font,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.lightText,
        ),
        headlineMedium: TextStyle(
          fontFamily: _font,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.lightText,
        ),
        bodyLarge: TextStyle(
          fontFamily: _font,
          fontSize: 16,
          color: AppColors.lightText,
        ),
        bodyMedium: TextStyle(
          fontFamily: _font,
          fontSize: 14,
          color: AppColors.lightTextSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.lightText,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentGreen,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      timePickerTheme: TimePickerThemeData(
        dayPeriodColor: AppColors.accentGreen,
        dayPeriodTextColor: AppColors.lightText,
        hourMinuteColor: AppColors.accentGreen,
        hourMinuteTextColor: Colors.white,
        dialHandColor: AppColors.accentGreen,
        dialBackgroundColor: AppColors.lightCard,
        dialTextColor: AppColors.lightText,
        entryModeIconColor: AppColors.lightText,
        helpTextStyle: TextStyle(color: AppColors.lightTextSecondary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkText,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: _font,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.darkText,
        ),
        headlineMedium: TextStyle(
          fontFamily: _font,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
        ),
        bodyLarge: TextStyle(
          fontFamily: _font,
          fontSize: 16,
          color: AppColors.darkText,
        ),
        bodyMedium: TextStyle(
          fontFamily: _font,
          fontSize: 14,
          color: AppColors.darkTextSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.darkText,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentGreen,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      timePickerTheme: TimePickerThemeData(
        dayPeriodColor: AppColors.accentGreen,
        dayPeriodTextColor: AppColors.darkText,
        hourMinuteColor: AppColors.accentGreen,
        hourMinuteTextColor: Colors.white,
        dialHandColor: AppColors.accentGreen,
        dialBackgroundColor: AppColors.darkCard,
        dialTextColor: AppColors.darkText,
        entryModeIconColor: AppColors.darkText,
        helpTextStyle: TextStyle(color: AppColors.darkTextSecondary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
