import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Emergency Kits Screen - Manage travel/baby/car kits
class EmergencyKitsScreen extends StatefulWidget {
  const EmergencyKitsScreen({super.key});

  static const routeName = '/emergency-kits';

  @override
  State<EmergencyKitsScreen> createState() => _EmergencyKitsScreenState();
}

class _EmergencyKitsScreenState extends State<EmergencyKitsScreen> {
  bool _isLoading = true;
  List<EmergencyKitWithItems> _kits = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final kitRepo = EmergencyKitRepository();
      _kits = await kitRepo.getAllKitsWithItems();
    } catch (e) {
      debugPrint('Error loading kits: $e');
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return Scaffold(
      backgroundColor: isDark ? voidBlack : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          copy.emergencyTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _kits.isEmpty
              ? _buildEmptyState(copy, textColor)
              : _buildKitsList(isDark, copy),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final kitRepo = EmergencyKitRepository();
          await kitRepo.createKitWithPresetItems(
            copy.kitTravelName, 
            KitType.travel, 
            [copy.kitPresetPainRelief, copy.kitPresetBandages, copy.kitPresetAntiseptic],
          );
          _loadData();
        },
        icon: const Icon(Icons.add),
        label: Text(copy.emergencyAdd),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations copy, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_services_outlined, size: 64, color: textColor.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(copy.emergencyEmpty, style: TextStyle(color: textColor.withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildKitsList(bool isDark, AppLocalizations copy) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _kits.length,
        itemBuilder: (context, index) {
          final kitWithItems = _kits[index];
          return _KitCard(kitWithItems: kitWithItems, isDark: isDark, copy: copy);
        },
      ),
    );
  }
}

class _KitCard extends StatelessWidget {
  final EmergencyKitWithItems kitWithItems;
  final bool isDark;
  final AppLocalizations copy;

  const _KitCard({required this.kitWithItems, required this.isDark, required this.copy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kit = kitWithItems.kit;
    
    IconData icon;
    Color color;
    switch (kit.type) {
      case KitType.travel:
        icon = Icons.flight;
        color = Colors.blue;
        break;
      case KitType.car:
        icon = Icons.directions_car;
        color = Colors.green;
        break;
      case KitType.kids:
        icon = Icons.child_care;
        color = Colors.pink;
        break;
      case KitType.elderly:
        icon = Icons.elderly;
        color = Colors.orange;
        break;
      case KitType.custom:
        icon = Icons.medical_services;
        color = theme.colorScheme.primary;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kit.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    copy.emergencyItems(kitWithItems.items.length),
                    style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
            if (kitWithItems.items.isNotEmpty)
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  value: kitWithItems.progress,
                  strokeWidth: 4,
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  color: kitWithItems.progress == 1.0 ? Colors.green : color,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
