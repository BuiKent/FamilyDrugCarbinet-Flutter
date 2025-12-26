import 'package:flutter/material.dart';

// ============================================
// Electric Palette - iOS 26 Glassmorphism
// ============================================
const Color electricOrange = Color(0xFFFF6B35); // Neon Orange - Primary action
const Color electricCyan = Color(0xFF00E5FF); // Neon Cyan - Primary brand
const Color electricPurple = Color(0xFFD500F9); // Neon Purple - Accent

// ============================================
// Backgrounds
// ============================================
const Color midnightBlue = Color(0xFF0F172A); // Deep Blue Black - Main background
const Color voidBlack = Color(0xFF050505); // Almost Black - Surface
const Color deepNavy = Color(0xFF1E293B); // Lighter Navy - Surface variant

// ============================================
// Glass Colors (Dark Mode)
// ============================================
final Color glassWhite = const Color(0xFFFFFFFF).withValues(alpha: 0.10);
final Color glassWhiteStrong = const Color(0xFFFFFFFF).withValues(alpha: 0.20);
final Color glassDark = const Color(0xFF000000).withValues(alpha: 0.30);
final Color glassDarkStrong = const Color(0xFF000000).withValues(alpha: 0.50);

// ============================================
// Text Colors
// ============================================
const Color textWhite = Color(0xFFFFFFFF);
const Color textGray = Color(0xFF94A3B8);
const Color textDark = Color(0xFF0F172A);

// ============================================
// Material Theme Mapping (Dark)
// ============================================
const Color primary = electricCyan;
const Color onPrimary = textWhite;
final Color primaryContainer = electricCyan.withValues(alpha: 0.2);
const Color onPrimaryContainer = electricCyan;

const Color surface = voidBlack;
const Color onSurface = textWhite;
const Color surfaceVariant = deepNavy;
const Color onSurfaceVariant = textGray;

const Color background = midnightBlue;
const Color onBackground = textWhite;

const Color error = Color(0xFFFF5252);
const Color onError = textWhite;

// ============================================
// Light Theme Colors (Frosted Glass Background + Solid Cards)
// ============================================
// Backgrounds - Clinic style
const Color clinicMilk = Color(0xFFEEF4F9); // White with blue tint
const Color softClinicMist = Color(0xFFE1ECF5); // Slightly deeper

const Color daylightWhite = clinicMilk;
const Color softMist = softClinicMist;

// Orbs for Light Theme
const Color tealOrb = Color(0xFF00C4DB);
const Color amberOrb = Color(0xFFFFB347);
const Color softGreenOrb = Color(0xFFA7F3D0);

final Color frostedOverlay = const Color(0xFFFFFFFF).withValues(alpha: 0.85);

// Surface - Solid white cards
const Color lightSurfaceLow = Color(0xFFFFFFFF);
const Color lightSurfaceHigh = Color(0xFFFFFFFF);

// Glass Colors (Light Mode)
final Color lightGlassBase = const Color(0xFFFFFFFF).withValues(alpha: 0.70);
const Color lightGlassBorder = Color(0xFFCBD5F5);
final Color lightGlassBorderFaint = const Color(0xFFE5E7EB).withValues(alpha: 0.30);
final Color lightGlassShadow = const Color(0xFF94A3B8).withValues(alpha: 0.18);

// Text Colors (Light Mode)
const Color lightTextPrimary = Color(0xFF000000); // Pure black
const Color lightTextSecondary = Color(0xFF374151); // Gray-700
const Color lightTextTertiary = Color(0xFF6B7280); // Gray-500

// Accents (Light Mode - Reduced Saturation)
const Color lightElectricCyan = Color(0xFF00D5F0);
const Color lightElectricPurple = Color(0xFFC000F0);
const Color lightElectricOrange = Color(0xFFFF6B35);

// Light Theme Material Mapping
const Color lightPrimary = lightElectricCyan;
const Color lightOnPrimary = lightTextPrimary;
final Color lightPrimaryContainer = lightElectricCyan.withValues(alpha: 0.15);
const Color lightOnPrimaryContainer = Color(0xFF006064);

const Color lightSurface = lightSurfaceLow;
const Color lightOnSurface = lightTextPrimary;
const Color lightSurfaceVariant = softMist;
const Color lightOnSurfaceVariant = lightTextSecondary;

const Color lightBackground = daylightWhite;
const Color lightOnBackground = lightTextPrimary;

const Color lightError = Color(0xFFDC2626); // Darker red for light background
const Color lightOnError = textWhite;

class AppColors {
  static const Color primary = electricCyan;
  static const Color accent = electricOrange;
  static Color background(bool isDark) => isDark ? midnightBlue : daylightWhite;
}
