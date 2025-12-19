import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';

/// Custom TextTheme with Material 3 type scale
/// Base sizes - use ResponsiveHelper for adaptive sizing
TextTheme _buildLightTextTheme() {
  return const TextTheme(
    // Display - Hero headlines (reduced for compact UI)
    displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.w400, letterSpacing: -0.25, color: lightTextPrimary),
    displayMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.w400, color: lightTextPrimary),
    displaySmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w400, color: lightTextPrimary),
    // Headline - Section titles (reduced)
    headlineLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w400, color: lightTextPrimary),
    headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w400, color: lightTextPrimary),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: lightTextPrimary),
    // Title - Card headers (reduced)
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: lightTextPrimary),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: lightTextPrimary),
    titleSmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: lightTextPrimary),
    // Body - Content text
    bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: lightTextPrimary),
    bodyMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, letterSpacing: 0.25, color: lightTextPrimary),
    bodySmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.4, color: lightTextSecondary),
    // Label - Buttons, badges
    labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: lightTextPrimary),
    labelMedium: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: lightTextPrimary),
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: lightTextSecondary),
  );
}

TextTheme _buildDarkTextTheme() {
  return const TextTheme(
    // Display - Hero headlines (reduced for compact UI)
    displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.w400, letterSpacing: -0.25, color: textWhite),
    displayMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.w400, color: textWhite),
    displaySmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w400, color: textWhite),
    // Headline - Section titles (reduced)
    headlineLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w400, color: textWhite),
    headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w400, color: textWhite),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: textWhite),
    // Title - Card headers (reduced)
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: textWhite),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: textWhite),
    titleSmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: textWhite),
    // Body - Content text
    bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: textWhite),
    bodyMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, letterSpacing: 0.25, color: textWhite),
    bodySmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.4, color: textGray),
    // Label - Buttons, badges
    labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: textWhite),
    labelMedium: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: textWhite),
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: textGray),
  );
}

/// Build Light Theme
ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: lightPrimary,
      onPrimary: lightOnPrimary,
      primaryContainer: lightPrimaryContainer,
      onPrimaryContainer: lightOnPrimaryContainer,
      surface: lightSurface,
      onSurface: lightOnSurface,
      surfaceContainerHighest: lightSurfaceVariant,
      onSurfaceVariant: lightOnSurfaceVariant,
      error: lightError,
      onError: lightOnError,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    cardTheme: CardThemeData(
      elevation: AppElevation.medium,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: lightTextPrimary,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.95),
      indicatorColor: lightElectricCyan.withValues(alpha: 0.2),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, color: lightTextSecondary),
      ),
    ),
    textTheme: _buildLightTextTheme(),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: AppRadius.mdAll,
        borderSide: BorderSide(color: lightGlassBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdAll,
        borderSide: BorderSide(color: lightGlassBorder),
      ),
    ),
  );
}

/// Build Dark Theme
ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceVariant,
      onSurfaceVariant: onSurfaceVariant,
      error: error,
      onError: onError,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      color: glassWhite,
      surfaceTintColor: Colors.transparent,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: textWhite,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: voidBlack.withValues(alpha: 0.7),
      indicatorColor: electricCyan.withValues(alpha: 0.2),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, color: textGray),
      ),
    ),
    textTheme: _buildDarkTextTheme(),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glassWhite,
      border: OutlineInputBorder(
        borderRadius: AppRadius.mdAll,
        borderSide: BorderSide(color: glassWhiteStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdAll,
        borderSide: BorderSide(color: glassWhiteStrong),
      ),
    ),
  );
}
