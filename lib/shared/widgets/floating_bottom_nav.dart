import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Floating Glass Bottom Navigation Bar matching Kotlin's BottomNavigationBar
/// 
/// Features:
/// - Floating pill-shaped container
/// - Glass background with subtle gradient border
/// - Shadow for depth
/// - White icons with alpha for inactive state
/// - Auto-adjust for banner ad height
class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.hasBannerAd = false, // When true, adds extra padding for banner
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingBottomNavItem> items;
  final bool hasBannerAd;

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    // Theme-aware colors - improved light theme visibility
    final bgColor = isDarkTheme 
        ? voidBlack.withValues(alpha: 0.7) 
        : const Color(0xFFF1F5F9);  // Soft gray instead of white
    final shadowColor = isDarkTheme 
        ? electricCyan.withValues(alpha: 0.2) 
        : const Color(0xFF0891B2).withValues(alpha: 0.15);
    final borderColor = isDarkTheme 
        ? Colors.white.withValues(alpha: 0.1) 
        : const Color(0xFF0891B2).withValues(alpha: 0.3);  // Cyan tint border
    final iconColor = isDarkTheme ? textWhite : const Color(0xFF334155);
    final activeIconTint = isDarkTheme ? electricCyan : const Color(0xFF0891B2);

    // Simple margins - system padding handled by parent
    return Padding(
      padding: const EdgeInsets.only(
        top: 8,
        left: 16,
        right: 16,
      ),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = index == currentIndex;
            
            return IconButton(
              onPressed: () => onTap(index),
              icon: Icon(
                isSelected ? item.selectedIcon : item.icon,
                size: 32,
                color: isSelected 
                    ? activeIconTint 
                    : iconColor.withValues(alpha: 0.5),
              ),
              tooltip: item.label,
            );
          }),
        ),
      ),
    );
  }
}

/// Navigation item for FloatingBottomNav
class FloatingBottomNavItem {
  const FloatingBottomNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
