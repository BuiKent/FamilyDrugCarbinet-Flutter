import 'package:flutter/material.dart';

/// Centralized spacing values (Material 3 based)
/// Use these instead of hardcoded values
class AppSpacing {
  AppSpacing._();
  
  /// Extra small: 4dp
  static const double xs = 4.0;
  /// Small: 8dp
  static const double sm = 8.0;
  /// Medium-small: 12dp
  static const double md = 12.0;
  /// Medium: 16dp (default padding)
  static const double lg = 16.0;
  /// Large: 24dp
  static const double xl = 24.0;
  /// Extra large: 32dp
  static const double xxl = 32.0;
  /// Huge: 48dp
  static const double xxxl = 48.0;
  /// Giant: 64dp
  static const double giant = 64.0;
}

/// Centralized border radius values
class AppRadius {
  AppRadius._();
  
  /// Small: 8dp (buttons, chips)
  static const double sm = 8.0;
  /// Medium: 12dp (inputs, small cards)
  static const double md = 12.0;
  /// Large: 16dp (default cards)
  static const double lg = 16.0;
  /// Extra large: 24dp (glass cards)
  static const double xl = 24.0;
  /// Pill: 32dp (floating nav, pills)
  static const double pill = 32.0;
  /// Circle: 999dp
  static const double circle = 999.0;
  
  /// Rounded corners
  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get pillAll => BorderRadius.circular(pill);
}

/// Responsive breakpoints (Material 3 based)
class AppBreakpoints {
  AppBreakpoints._();
  
  /// Compact phone: < 600dp
  static const double phone = 600.0;
  /// Medium tablet: 600-840dp
  static const double tablet = 840.0;
  /// Expanded tablet/desktop: > 840dp
  static const double desktop = 1200.0;
}

/// Device type enum
enum DeviceType { phone, tablet, desktop }

/// Responsive helper utility
class ResponsiveHelper {
  final BuildContext context;
  
  const ResponsiveHelper(this.context);
  
  /// Get screen width
  double get screenWidth => MediaQuery.of(context).size.width;
  
  /// Get screen height
  double get screenHeight => MediaQuery.of(context).size.height;
  
  /// Get text scale factor (accessibility)
  double get textScale => MediaQuery.of(context).textScaleFactor;
  
  /// Is compact phone
  bool get isPhone => screenWidth < AppBreakpoints.phone;
  
  /// Is medium tablet
  bool get isTablet => screenWidth >= AppBreakpoints.phone && screenWidth < AppBreakpoints.tablet;
  
  /// Is expanded (large tablet/desktop)
  bool get isDesktop => screenWidth >= AppBreakpoints.tablet;
  
  /// Get current device type
  DeviceType get deviceType {
    if (isDesktop) return DeviceType.desktop;
    if (isTablet) return DeviceType.tablet;
    return DeviceType.phone;
  }
  
  /// Responsive value based on device type
  T responsive<T>({
    required T phone,
    T? tablet,
    T? desktop,
  }) {
    switch (deviceType) {
      case DeviceType.desktop:
        return desktop ?? tablet ?? phone;
      case DeviceType.tablet:
        return tablet ?? phone;
      case DeviceType.phone:
        return phone;
    }
  }
  
  /// Get responsive padding
  EdgeInsets get screenPadding => EdgeInsets.symmetric(
    horizontal: responsive(
      phone: AppSpacing.lg,
      tablet: AppSpacing.xl,
      desktop: AppSpacing.xxl,
    ),
  );
  
  /// Get number of grid columns
  int get gridColumns => responsive(phone: 1, tablet: 2, desktop: 3);
}

/// Extension for easy access
extension ResponsiveExtension on BuildContext {
  ResponsiveHelper get responsive => ResponsiveHelper(this);
  bool get isPhone => responsive.isPhone;
  bool get isTablet => responsive.isTablet;
  bool get isDesktop => responsive.isDesktop;
}

/// Icon sizes
class AppIconSize {
  AppIconSize._();
  
  /// Tiny: 8dp
  static const double tiny = 8.0;
  /// Compact: 12dp
  static const double compact = 12.0;
  /// Extra small: 16dp
  static const double xs = 16.0;
  /// Small: 20dp
  static const double sm = 20.0;
  /// Medium: 24dp (default)
  static const double md = 24.0;
  /// Large: 28dp
  static const double lg = 28.0;
  /// Extra large: 32dp
  static const double xl = 32.0;
  /// Huge: 48dp
  static const double xxl = 48.0;
}

/// Elevation values
class AppElevation {
  AppElevation._();
  
  /// No elevation
  static const double none = 0.0;
  /// Low: 2dp
  static const double low = 2.0;
  /// Medium: 4dp
  static const double medium = 4.0;
  /// High: 8dp
  static const double high = 8.0;
  /// Very high: 16dp
  static const double veryHigh = 16.0;
}
