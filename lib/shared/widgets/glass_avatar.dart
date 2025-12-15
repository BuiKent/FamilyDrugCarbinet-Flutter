import 'dart:io';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';

/// Standardized Glass-style Avatar
/// 
/// Use this widget for consistent avatar styling across the app.
/// Supports: icon, imageFile, imageUrl, or text initials
class GlassAvatar extends StatelessWidget {
  const GlassAvatar({
    super.key,
    this.icon,
    this.imageFile,
    this.imageUrl,
    this.initials,
    this.size = AvatarSize.medium,
    this.backgroundColor,
    this.foregroundColor,
    this.borderWidth = 1,
    this.onTap,
    this.showEditBadge = false,
  });

  /// Icon to display (lowest priority)
  final IconData? icon;
  
  /// Local file image (highest priority)
  final File? imageFile;
  
  /// Network image URL
  final String? imageUrl;
  
  /// Text initials (e.g., "AB")
  final String? initials;
  
  /// Size preset
  final AvatarSize size;
  
  /// Custom background color (default: electricCyan with alpha)
  final Color? backgroundColor;
  
  /// Custom foreground color (default: electricCyan)
  final Color? foregroundColor;
  
  /// Border width
  final double borderWidth;
  
  /// Tap callback
  final VoidCallback? onTap;
  
  /// Show edit/camera badge
  final bool showEditBadge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Size values
    final diameter = size.diameter;
    final iconSize = size.iconSize;
    final fontSize = size.fontSize;
    
    // Colors
    final bgColor = backgroundColor ?? electricCyan.withValues(alpha: 0.12);
    final fgColor = foregroundColor ?? electricCyan;
    final borderColor = isDark 
        ? electricCyan.withValues(alpha: 0.45)
        : lightElectricCyan.withValues(alpha: 0.45);

    Widget content;
    
    if (imageFile != null && imageFile!.existsSync()) {
      // Local file image (highest priority)
      content = ClipOval(
        child: Image.file(
          imageFile!,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(iconSize, fgColor),
        ),
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      // Network image
      content = ClipOval(
        child: Image.network(
          imageUrl!,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(iconSize, fgColor),
        ),
      );
    } else if (icon != null) {
      // Icon avatar
      content = Icon(icon, size: iconSize, color: fgColor);
    } else if (initials != null && initials!.isNotEmpty) {
      // Initials avatar
      content = Text(
        initials!.substring(0, initials!.length > 2 ? 2 : initials!.length).toUpperCase(),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: fgColor,
        ),
      );
    } else {
      // Default person icon
      content = Icon(Icons.person, size: iconSize, color: fgColor);
    }

    final avatar = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Center(child: content),
    );

    Widget result = avatar;
    
    // Add edit badge if needed
    if (showEditBadge) {
      result = Stack(
        children: [
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: electricCyan,
                border: Border.all(color: isDark ? voidBlack : Colors.white, width: 2),
              ),
              child: Icon(
                Icons.camera_alt,
                size: size.iconSize * 0.4,
                color: Colors.black,
              ),
            ),
          ),
        ],
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: result);
    }
    return result;
  }

  Widget _buildFallback(double iconSize, Color color) {
    return Icon(Icons.person, size: iconSize, color: color);
  }
}

/// Avatar size presets
enum AvatarSize {
  /// 32dp - for lists, compact UI
  small(32, 16, 12),
  /// 48dp - for cards, medium UI
  medium(48, 24, 16),
  /// 64dp - for headers
  large(64, 32, 20),
  /// 96dp - for profile pages
  extraLarge(96, 48, 28),
  /// 128dp - for hero sections
  huge(128, 64, 36);

  const AvatarSize(this.diameter, this.iconSize, this.fontSize);
  
  final double diameter;
  final double iconSize;
  final double fontSize;
}
