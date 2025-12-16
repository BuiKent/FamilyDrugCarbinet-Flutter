import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Medicine sort options
enum MedicineSortOption {
  expiryAsc,
  expiryDesc,
  nameAsc,
  nameDesc,
  quantityAsc,
  quantityDesc,
}

/// Group Cabinet Screen - Shows medicines in a specific group
class GroupCabinetScreen extends StatefulWidget {
  const GroupCabinetScreen({
    super.key,
    required this.groupId,
    this.groupLabel,
  });

  final String groupId;
  final String? groupLabel;
  static const routeName = '/group';

  @override
  State<GroupCabinetScreen> createState() => _GroupCabinetScreenState();
}

class _GroupCabinetScreenState extends State<GroupCabinetScreen> {
  bool _isLoading = true;
  List<InventoryItem> _medicines = [];
  MedicineSortOption _sortOption = MedicineSortOption.expiryAsc;
  String _groupLabel = '';

  @override
  void initState() {
    super.initState();
    _groupLabel = widget.groupLabel ?? widget.groupId;
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    try {
      final inventoryRepo = InventoryRepository();
      // TODO: Filter by group ID
      final all = await inventoryRepo.getAll();
      setState(() {
        _medicines = all;
        _isLoading = false;
      });
      _sortMedicines();
    } catch (e) {
      debugPrint('Error loading medicines: $e');
      setState(() => _isLoading = false);
    }
  }

  void _sortMedicines() {
    setState(() {
      switch (_sortOption) {
        case MedicineSortOption.expiryAsc:
          _medicines.sort((a, b) => (a.expiryDate ?? DateTime(2099))
              .compareTo(b.expiryDate ?? DateTime(2099)));
          break;
        case MedicineSortOption.expiryDesc:
          _medicines.sort((a, b) => (b.expiryDate ?? DateTime(2099))
              .compareTo(a.expiryDate ?? DateTime(2099)));
          break;
        case MedicineSortOption.nameAsc:
          _medicines.sort((a, b) => a.medicineId.compareTo(b.medicineId));
          break;
        case MedicineSortOption.nameDesc:
          _medicines.sort((a, b) => b.medicineId.compareTo(a.medicineId));
          break;
        case MedicineSortOption.quantityAsc:
          _medicines.sort((a, b) => a.quantity.compareTo(b.quantity));
          break;
        case MedicineSortOption.quantityDesc:
          _medicines.sort((a, b) => b.quantity.compareTo(a.quantity));
          break;
      }
    });
  }

  void _changeSortOption(MedicineSortOption option) {
    _sortOption = option;
    _sortMedicines();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDark ? voidBlack : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _groupLabel.isEmpty ? copy.groupTitleDefault : _groupLabel,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<MedicineSortOption>(
            icon: Icon(Icons.sort, color: textColor),
            onSelected: _changeSortOption,
            itemBuilder: (context) => [
              _buildSortMenuItem(
                  copy.groupSortExpiryAsc, MedicineSortOption.expiryAsc),
              _buildSortMenuItem(
                  copy.groupSortExpiryDesc, MedicineSortOption.expiryDesc),
              const PopupMenuDivider(),
              _buildSortMenuItem(
                  copy.groupSortNameAsc, MedicineSortOption.nameAsc),
              _buildSortMenuItem(
                  copy.groupSortNameDesc, MedicineSortOption.nameDesc),
              const PopupMenuDivider(),
              _buildSortMenuItem(
                  copy.groupSortQtyAsc, MedicineSortOption.quantityAsc),
              _buildSortMenuItem(
                  copy.groupSortQtyDesc, MedicineSortOption.quantityDesc),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to add medicine with group pre-selected
        },
        backgroundColor: electricCyan,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _buildBody(copy, isDark, textColor),
    );
  }

  PopupMenuItem<MedicineSortOption> _buildSortMenuItem(
      String label, MedicineSortOption option) {
    return PopupMenuItem(
      value: option,
      child: Row(
        children: [
          Text(label),
          if (_sortOption == option) ...[
            const SizedBox(width: 8),
            Icon(Icons.check, size: 18, color: electricCyan),
          ],
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations copy, bool isDark, Color textColor) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_medicines.isEmpty) {
      return _buildEmptyState(copy, isDark, textColor);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Stats card
        _buildStatsCard(copy, isDark),
        const SizedBox(height: 16),

        // Medicine list
        ..._medicines.map((med) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildMedicineCard(med, isDark, textColor),
            )),
      ],
    );
  }

  Widget _buildEmptyState(AppLocalizations copy, bool isDark, Color textColor) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2,
              size: 80,
              color: electricCyan.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 20),
            Text(
              copy.groupEmptyTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              copy.groupEmptyDesc(_groupLabel),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: Text(copy.groupAddFirst),
              style: ElevatedButton.styleFrom(
                backgroundColor: electricCyan,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(AppLocalizations copy, bool isDark) {
    final expiringSoon = _medicines
        .where((m) =>
            m.expiryDate != null &&
            m.expiryDate!.difference(DateTime.now()).inDays <= 30 &&
            m.expiryDate!.isAfter(DateTime.now()))
        .length;
    final expired = _medicines
        .where(
            (m) => m.expiryDate != null && m.expiryDate!.isBefore(DateTime.now()))
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: electricCyan.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            copy.groupStatsTotal,
            _medicines.length.toString(),
            electricCyan,
          ),
          _buildStatItem(
            copy.groupStatsExpiring,
            expiringSoon.toString(),
            Colors.amber,
          ),
          _buildStatItem(
            copy.groupStatsExpired,
            expired.toString(),
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildMedicineCard(
      InventoryItem inventory, bool isDark, Color textColor) {
    final expiryText = inventory.expiryDate != null
        ? '${inventory.expiryDate!.day}/${inventory.expiryDate!.month}/${inventory.expiryDate!.year}'
        : 'No expiry';

    return InkWell(
      onTap: () {
        // TODO: Navigate to medicine detail
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Medicine #${inventory.medicineId}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${inventory.quantity.toStringAsFixed(0)} ${inventory.unit}',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              expiryText,
              style: TextStyle(
                fontSize: 12,
                color: _getExpiryColor(inventory.expiryDate),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getExpiryColor(DateTime? expiry) {
    if (expiry == null) return Colors.grey;
    final daysLeft = expiry.difference(DateTime.now()).inDays;
    if (daysLeft < 0) return Colors.red;
    if (daysLeft <= 30) return Colors.amber;
    return Colors.green;
  }
}
