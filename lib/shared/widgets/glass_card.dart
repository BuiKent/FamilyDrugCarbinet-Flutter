import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';

/// GlassCard - 100% matching Kotlin BlurredGlassCard
/// 
/// Uses nested Container trick for gradient border (Flutter doesn't support gradient borders natively)
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12.0), // Standard MD spacing
    this.borderRadius = 24.0, // Standard XL radius
    this.onTap,
    this.elevation = 0.0,
    this.borderColor,
    this.borderAlpha,
  });

  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final double elevation;
  final Color? borderColor;
  final double? borderAlpha;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Background gradient alpha (match Kotlin)
    final bgAlphaTop = isDark ? 0.18 : 0.85;
    final bgAlphaBottom = isDark ? 0.08 : 0.60;
    const bgColor = Colors.white;
    
    // Border alpha (match Kotlin)
    final hasCustomBorder = borderColor != null;
    final borderTopAlpha = borderAlpha ?? (hasCustomBorder ? 0.5 : (isDark ? 0.5 : 0.8));
    final borderBottomAlpha = borderAlpha != null 
        ? borderAlpha! * 0.2 
        : (hasCustomBorder ? 0.1 : (isDark ? 0.1 : 0.2));
    final borderBaseColor = borderColor ?? (isDark ? Colors.white : lightGlassBorder);
    
    // Shadow
    final shadowColor = borderColor ?? (isDark ? Colors.white : lightGlassShadow);

    // OUTER Container = Gradient Border
    Widget card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        // Shadow (only when elevation > 0 in dark, always in light)
        boxShadow: (elevation > 0 || !isDark)
            ? [
                BoxShadow(
                  color: shadowColor.withValues(alpha: isDark ? 0.15 : 0.18),
                  blurRadius: (elevation + 4) * 2,
                  offset: Offset(0, elevation + 2),
                  spreadRadius: -2,
                ),
              ]
            : null,
        // GRADIENT BORDER (Kotlin style - top brighter, bottom darker)
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            borderBaseColor.withValues(alpha: borderTopAlpha),
            borderBaseColor.withValues(alpha: borderBottomAlpha),
          ],
        ),
      ),
      child: Container(
        margin: const EdgeInsets.all(1.5), // Border width
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius - 1.5),
          // SOLID base color (prevents border bleeding through)
          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius - 1.5),
            // White overlay gradient (glass effect)
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                bgColor.withValues(alpha: bgAlphaTop),
                bgColor.withValues(alpha: bgAlphaBottom),
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius - 1.5),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: (borderColor ?? electricCyan).withValues(alpha: 0.1),
          highlightColor: Colors.white.withValues(alpha: isDark ? 0.05 : 0.1),
          child: card,
        ),
      );
    }

    return card;
  }
}

/// GlassButton - Matching Kotlin GlassButton
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.icon,
    this.containerColor,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final String text;
  final IconData? icon;
  final Color? containerColor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = containerColor ?? electricOrange;
    final contentColor = isDark ? textWhite : lightTextPrimary;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: primaryColor.withValues(alpha: isDark ? 0.5 : 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor.withValues(alpha: isDark ? 0.8 : 0.9),
          foregroundColor: contentColor,
          disabledBackgroundColor: primaryColor.withValues(alpha: 0.3),
          disabledForegroundColor: contentColor.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: borderColor.withValues(alpha: enabled ? 0.2 : 0.1),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          elevation: 0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(text, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

/// GlassBadge
class GlassBadge extends StatelessWidget {
  const GlassBadge({
    super.key,
    required this.text,
    this.icon,
    this.primaryColor = electricOrange,
    this.secondaryColor,
  });

  final String text;
  final IconData? icon;
  final Color primaryColor;
  final Color? secondaryColor;

  @override
  Widget build(BuildContext context) {
    final secondary = secondaryColor ?? 
        HSLColor.fromColor(primaryColor).withLightness(0.5).toColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryColor, secondary]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// GlassFeatureCard
class GlassFeatureCard extends StatelessWidget {
  const GlassFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.accentColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtextColor = isDark ? Colors.white70 : Colors.black54;

    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      borderColor: accentColor,
      borderAlpha: 0.4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: isDark ? 0.25 : 0.15),
            ),
            child: Icon(icon, color: accentColor, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: textColor,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: TextStyle(
              fontSize: 11,
              color: subtextColor,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// ProColors
class ProColors {
  static const Color electricBlue = Color(0xFF0080FF);
  static const Color neonPurple = Color(0xFF8B00FF);
  static const Color vividPink = Color(0xFFFF1493);
  static const Color teal = Color(0xFF20B2AA);
  static const Color electricOrange = Color(0xFFFF6B35);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color electricCyan = Color(0xFF00E5FF);
  static const Color gold = Color(0xFFFFD700);
  static const Color amber = Color(0xFFFFC107);
}

typedef LiquidGlassCard = GlassCard;
