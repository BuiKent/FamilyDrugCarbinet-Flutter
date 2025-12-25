import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_ui.dart';
import 'emergency_kit_detail_screen.dart';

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

  Future<void> _navigateToDetail(EmergencyKitWithItems kitWithItems) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmergencyKitDetailScreen(kitId: kitWithItems.kit.id),
      ),
    );
    if (result == true) {
      _loadData();
    }
  }

  Future<void> _createNewKit() async {
    final copy = AppLocalizations.of(context)!;
    
    // Show kit type picker
    final kitType = await showGlassBottomSheet<KitType>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.emergencySelectType,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildKitTypeOption(Icons.flight, copy.kitTravelName, KitType.travel, Colors.blue),
            _buildKitTypeOption(Icons.directions_car, copy.kitCarName, KitType.car, Colors.green),
            _buildKitTypeOption(Icons.child_care, copy.kitKidsName, KitType.kids, Colors.pink),
            _buildKitTypeOption(Icons.elderly, copy.kitElderlyName, KitType.elderly, Colors.orange),
            _buildKitTypeOption(Icons.medical_services, copy.kitCustomName, KitType.custom, Colors.purple),
          ],
        ),
      ),
    );

    if (kitType != null) {
      try {
        final kitRepo = EmergencyKitRepository();
        List<String> presets;
        String name;
        
        switch (kitType) {
          case KitType.travel:
            name = copy.kitTravelName;
            presets = [copy.kitPresetPainRelief, copy.kitPresetBandages, copy.kitPresetAntiseptic];
            break;
          case KitType.car:
            name = copy.kitCarName;
            presets = [copy.kitPresetPainRelief, copy.kitPresetBandages];
            break;
          case KitType.kids:
            name = copy.kitKidsName;
            presets = [copy.kitPresetFeverReducer, copy.kitPresetBandages];
            break;
          case KitType.elderly:
            name = copy.kitElderlyName;
            presets = [copy.kitPresetPainRelief];
            break;
          case KitType.custom:
            name = copy.kitCustomName;
            presets = [];
            break;
        }
        
        await kitRepo.createKitWithPresetItems(name, kitType, presets);
        _loadData();
      } catch (e) {
        debugPrint('Error creating kit: $e');
      }
    }
  }

  Widget _buildKitTypeOption(IconData icon, String label, KitType type, Color color) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(label),
      onTap: () => Navigator.pop(context, type),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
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
        heroTag: 'emergency_kit_add_fab',
        onPressed: _createNewKit,
        icon: const Icon(Icons.add),
        label: Text(copy.emergencyAdd),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations copy, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_services_outlined, size: 64, color: textColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(copy.emergencyEmpty, style: TextStyle(color: textColor.withOpacity(0.5))),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _createNewKit,
            icon: const Icon(Icons.add),
            label: Text(copy.emergencyAdd),
          ),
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
          return _KitCard(
            kitWithItems: kitWithItems, 
            isDark: isDark, 
            copy: copy,
            onTap: () => _navigateToDetail(kitWithItems),
          );
        },
      ),
    );
  }
}

class _KitCard extends StatelessWidget {
  final EmergencyKitWithItems kitWithItems;
  final bool isDark;
  final AppLocalizations copy;
  final VoidCallback onTap;

  const _KitCard({
    required this.kitWithItems, 
    required this.isDark, 
    required this.copy,
    required this.onTap,
  });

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.12),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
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
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 18,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    copy.emergencyItems(kitWithItems.items.length),
                    style: TextStyle(color: (isDark ? Colors.white : Colors.black).withOpacity(0.6)),
                  ),
                ],
              ),
            ),
            if (kitWithItems.items.isNotEmpty)
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      value: kitWithItems.progress,
                      strokeWidth: 4,
                      backgroundColor: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
                      color: kitWithItems.progress == 1.0 ? Colors.green : color,
                    ),
                  ),
                  if (kitWithItems.progress == 1.0)
                    const Icon(Icons.check, color: Colors.green, size: 20),
                ],
              ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: (isDark ? Colors.white : Colors.black).withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}
