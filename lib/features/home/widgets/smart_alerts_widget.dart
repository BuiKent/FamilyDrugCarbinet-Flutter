import 'package:flutter/material.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_dimensions.dart';

/// Smart Alerts Widget - Shows expiring medicines and low stock warnings
/// Displays proactive alerts to help users manage their medicine cabinet
class SmartAlertsWidget extends StatefulWidget {
  const SmartAlertsWidget({super.key});

  @override
  State<SmartAlertsWidget> createState() => _SmartAlertsWidgetState();
}

class _SmartAlertsWidgetState extends State<SmartAlertsWidget> {
  List<MedicineWithInventory> _expiringMedicines = [];
  List<MedicineWithInventory> _lowStockMedicines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    try {
      final cabinetRepo = CabinetRepository();
      final medicineRepo = MedicineRepository();
      
      // Get default cabinet
      final cabinet = await cabinetRepo.getDefault();
      if (cabinet == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      
      // Get expiring medicines (within 7 days)
      _expiringMedicines = await medicineRepo.getExpiringMedicines(cabinet.id!, 7);
      
      // Get all medicines and filter low stock (< 3 units)
      final allMedicines = await medicineRepo.getMedicinesWithInventory(cabinet.id!);
      _lowStockMedicines = allMedicines
          .where((m) => m.quantity > 0 && m.quantity < 3)
          .toList();
      
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error loading smart alerts: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const SizedBox.shrink();
    if (_expiringMedicines.isEmpty && _lowStockMedicines.isEmpty) return const SizedBox.shrink();

    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;  

    return Column(
      children: [
        // Expiring Soon Alert
        if (_expiringMedicines.isNotEmpty)
          _AlertCard(
            icon: Icons.warning_amber_rounded,
            iconColor: electricOrange,
            title: copy.alertExpiringSoon,
            count: _expiringMedicines.length,
            subtitle: _expiringMedicines.take(2).map((m) => m.name).join(', '),
            isDark: isDark,
            onTap: () => _showExpiringList(context, copy),
          ),
        
        // Low Stock Warning
        if (_lowStockMedicines.isNotEmpty)
          _AlertCard(
            icon: Icons.inventory_2_outlined,
            iconColor: Colors.red,
            title: copy.alertLowStock,
            count: _lowStockMedicines.length,
            subtitle: _lowStockMedicines.take(2).map((m) => m.name).join(', '),
            isDark: isDark,
            onTap: () => _showLowStockList(context, copy),
          ),
      ],
    );
  }

  void _showExpiringList(BuildContext context, AppLocalizations copy) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AlertListSheet(
        title: copy.alertExpiringSoon,
        icon: Icons.warning_amber_rounded,
        iconColor: electricOrange,
        medicines: _expiringMedicines,
        getSubtitle: (m) {
          final days = m.daysUntilExpiry;
          if (days == null) return '';
          return days <= 0 ? copy.alertExpiredDaysAgo(-days) : copy.alertExpiresInDays(days);
        },
      ),
    );
  }

  void _showLowStockList(BuildContext context, AppLocalizations copy) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AlertListSheet(
        title: copy.alertLowStock,
        icon: Icons.inventory_2_outlined,
        iconColor: Colors.red,
        medicines: _lowStockMedicines,
        getSubtitle: (m) => copy.alertRemainingQty(m.quantity.toStringAsFixed(1)),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final int count;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  const _AlertCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.count,
    required this.subtitle,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark 
        ? iconColor.withValues(alpha: 0.15)
        : iconColor.withValues(alpha: 0.1);
    final borderColor = iconColor.withValues(alpha: 0.3);
    final textColor = isDark ? textWhite : lightTextPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(10), // Reduced magic number temporarily for exact layout
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: AppIconSize.compact),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: iconColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          count.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: textColor.withValues(alpha: 0.5), size: AppIconSize.compact),
          ],
        ),
      ),
    );
  }
}

class _AlertListSheet extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<MedicineWithInventory> medicines;
  final String Function(MedicineWithInventory) getSubtitle;

  const _AlertListSheet({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.medicines,
    required this.getSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? voidBlack : Colors.white;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: textColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          // List
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: medicines.length,
              itemBuilder: (context, index) {
                final med = medicines[index];
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.medication, color: iconColor),
                  ),
                  title: Text(med.name, style: TextStyle(color: textColor)),
                  subtitle: Text(
                    getSubtitle(med),
                    style: TextStyle(color: textColor.withValues(alpha: 0.6)),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context, 
                      '/medicine-detail',
                      arguments: med.id,
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}
