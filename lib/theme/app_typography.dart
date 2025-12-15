import 'dart:io';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';

/// Cross-platform Typography following:
/// - Material 3 Type Scale (Android)
/// - Apple Human Interface Guidelines (iOS)
/// 
/// Usage: Theme.of(context).textTheme.bodyLarge
class AppTypography {
  AppTypography._();

  /// Check if running on iOS
  static bool get isIOS => Platform.isIOS;

  /// Get platform-aware text theme for light mode
  static TextTheme light(BuildContext context) {
    return _buildTextTheme(
      context: context,
      primaryColor: lightTextPrimary,
      secondaryColor: lightTextSecondary,
    );
  }

  /// Get platform-aware text theme for dark mode
  static TextTheme dark(BuildContext context) {
    return _buildTextTheme(
      context: context,
      primaryColor: textWhite,
      secondaryColor: textGray,
    );
  }

  static TextTheme _buildTextTheme({
    required BuildContext context,
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    final responsive = ResponsiveHelper(context);
    final isLargeDevice = responsive.isTablet || responsive.isDesktop;
    
    // Platform-specific base sizes
    // iOS uses slightly larger body text (17 vs 16)
    final bodyBase = isIOS ? 17.0 : 16.0;
    final bodySmallBase = isIOS ? 15.0 : 14.0;
    
    return TextTheme(
      // ===== DISPLAY - Hero headlines =====
      // Material: 57/45/36 | iOS: 34 (largeTitle)
      displayLarge: TextStyle(
        fontSize: isLargeDevice ? 57 : (isIOS ? 34 : 52),
        fontWeight: FontWeight.w400,
        letterSpacing: isIOS ? 0.37 : -0.25,
        height: 1.12,
        color: primaryColor,
      ),
      displayMedium: TextStyle(
        fontSize: isLargeDevice ? 45 : 40,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.16,
        color: primaryColor,
      ),
      displaySmall: TextStyle(
        fontSize: isLargeDevice ? 36 : 32,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.22,
        color: primaryColor,
      ),

      // ===== HEADLINE - Section titles =====
      // Material: 32/28/24 | iOS: 28/22/20 (title/title2/title3)
      headlineLarge: TextStyle(
        fontSize: isLargeDevice ? 32 : (isIOS ? 28 : 28),
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.25,
        color: primaryColor,
      ),
      headlineMedium: TextStyle(
        fontSize: isLargeDevice ? 28 : (isIOS ? 22 : 24),
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.29,
        color: primaryColor,
      ),
      headlineSmall: TextStyle(
        fontSize: isLargeDevice ? 24 : (isIOS ? 20 : 20),
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.33,
        color: primaryColor,
      ),

      // ===== TITLE - Card headers, list items =====
      // Material: 22/16/14 | iOS: 17 headline (semibold)
      titleLarge: TextStyle(
        fontSize: isLargeDevice ? 22 : (isIOS ? 17 : 20),
        fontWeight: isIOS ? FontWeight.w600 : FontWeight.w500,
        letterSpacing: isIOS ? -0.41 : 0,
        height: 1.27,
        color: primaryColor,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.5,
        color: primaryColor,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
        color: primaryColor,
      ),

      // ===== BODY - Main content text =====
      // Material: 16/14/12 | iOS: 17/15/13 (body/subhead/footnote)
      bodyLarge: TextStyle(
        fontSize: bodyBase,
        fontWeight: FontWeight.w400,
        letterSpacing: isIOS ? -0.41 : 0.5,
        height: 1.5,
        color: primaryColor,
      ),
      bodyMedium: TextStyle(
        fontSize: bodySmallBase,
        fontWeight: FontWeight.w400,
        letterSpacing: isIOS ? -0.24 : 0.25,
        height: 1.43,
        color: primaryColor,
      ),
      bodySmall: TextStyle(
        fontSize: isIOS ? 13 : 12,
        fontWeight: FontWeight.w400,
        letterSpacing: isIOS ? -0.08 : 0.4,
        height: 1.33,
        color: secondaryColor,
      ),

      // ===== LABEL - Buttons, badges, captions =====
      // Material: 14/12/11 | iOS: 12/11 (caption/caption2)
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
        color: primaryColor,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.33,
        color: primaryColor,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.45,
        color: secondaryColor,
      ),
    );
  }
}

/// Text style extensions for common modifications
extension TextStyleX on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.w700);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);
  
  TextStyle withColor(Color color) => copyWith(color: color);
  TextStyle withSize(double size) => copyWith(fontSize: size);
  TextStyle withHeight(double height) => copyWith(height: height);
}
