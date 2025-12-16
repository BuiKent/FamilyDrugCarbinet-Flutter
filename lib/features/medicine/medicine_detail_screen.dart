import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Medicine Detail Screen - Shows medicine info with actions
class MedicineDetailScreen extends StatefulWidget {
  const MedicineDetailScreen({super.key, required this.inventoryId});

  final int inventoryId;
  static const routeName = '/medicine/detail';

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  bool _isLoading = true;
  MedicineWithInventory? _medicine;
  MedicineGroup? _group;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final medicineRepo = MedicineRepository();
      final drugRef = DrugReferenceService();
      
      _medicine = await medicineRepo.getMedicineWithInventoryById(widget.inventoryId);
      if (_medicine != null) {
        final groups = await drugRef.getAllGroups();
        _group = groups.firstWhere(
          (g) => g.id == _medicine!.medicine.groupId,
          orElse: () => MedicineGroup(id: '', label: 'Unknown', iconKey: '', colorKey: ''),
        );
      }
    } catch (e) {
      debugPrint('Error loading medicine: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _takeDose() async {
    if (_medicine == null) return;
    
    final quantity = await _showQuantityDialog(
      title: 'Take Dose',
      maxQuantity: _medicine!.quantity,
    );
    
    if (quantity != null && quantity > 0) {
      try {
        final historyRepo = HistoryRepository();
        final medicineRepo = MedicineRepository();
        
        // Record usage
        await historyRepo.recordUsage(
          inventoryId: _medicine!.inventory.id,
          memberId: null,
          actionType: UsageActionType.take,
          amount: quantity,
          unit: _medicine!.unit,
        );
        
        // Update inventory
        await medicineRepo.updateQuantity(
          _medicine!.inventory.id,
          _medicine!.quantity - quantity,
        );
        
        _loadData(); // Refresh
      } catch (e) {
        debugPrint('Error taking dose: $e');
      }
    }
  }

  Future<void> _addStock() async {
    if (_medicine == null) return;
    
    final quantity = await _showQuantityDialog(
      title: 'Add Stock',
      maxQuantity: 999,
    );
    
    if (quantity != null && quantity > 0) {
      try {
        final medicineRepo = MedicineRepository();
        
        await medicineRepo.updateQuantity(
          _medicine!.inventory.id,
          _medicine!.quantity + quantity,
        );
        
        _loadData(); // Refresh
      } catch (e) {
        debugPrint('Error adding stock: $e');
      }
    }
  }

  Future<double?> _showQuantityDialog({
    required String title,
    required double maxQuantity,
  }) async {
    double quantity = 1;
    
    return showDialog<double>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: quantity > 1
                            ? () => setDialogState(() => quantity--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          quantity.toStringAsFixed(0),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: quantity < maxQuantity
                            ? () => setDialogState(() => quantity++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _medicine!.unit,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(quantity),
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteMedicine() async {
    if (_medicine == null) return;
    final copy = AppLocalizations.of(context)!;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(copy.medicineDetailDeleteConfirm),
        content: Text(copy.medicineDetailDeleteMessage(_medicine!.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(copy.medicineDetailDelete),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        final medicineRepo = MedicineRepository();
        await medicineRepo.deleteMedicine(_medicine!.medicine.id);
        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        debugPrint('Error deleting: $e');
      }
    }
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          copy.medicineDetailTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: textColor),
            onPressed: () {
              // TODO: Navigate to edit screen
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _deleteMedicine,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _medicine == null
              ? Center(child: Text('Medicine not found', style: TextStyle(color: textColor)))
              : _buildContent(copy, isDark, textColor),
      bottomNavigationBar: _medicine != null
          ? _buildBottomActions(copy, isDark)
          : null,
    );
  }

  Widget _buildContent(AppLocalizations copy, bool isDark, Color textColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _medicine!.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    if (_medicine!.isPrescription)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Rx', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Form & Strength
                Text(
                  '${_medicine!.form}${_medicine!.strength != null ? ' • ${_medicine!.strength}' : ''}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                ),
                
                if (_group != null) ...[
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(_group!.label),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                    labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Quantity & Expiry
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.inventory_2_rounded,
                  label: copy.medicineDetailQuantity,
                  value: '${_medicine!.quantity.toStringAsFixed(0)} ${_medicine!.unit}',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.calendar_today_rounded,
                  label: copy.medicineDetailExpiry,
                  value: _medicine!.expiryDate != null
                      ? '${_medicine!.expiryDate!.day}/${_medicine!.expiryDate!.month}/${_medicine!.expiryDate!.year}'
                      : 'N/A',
                  isDark: isDark,
                  isWarning: _medicine!.isExpired || _medicine!.isExpiringSoon,
                ),
              ),
            ],
          ),
          
          // Expiry warning
          if (_medicine!.isExpired || _medicine!.isExpiringSoon) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (_medicine!.isExpired ? Colors.red : Colors.orange).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: _medicine!.isExpired ? Colors.red : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _medicine!.isExpired
                        ? copy.medicineDetailExpired
                        : '${copy.medicineDetailExpiringSoon} - ${copy.medicineDetailDaysLeft(_medicine!.daysUntilExpiry ?? 0)}',
                    style: TextStyle(
                      color: _medicine!.isExpired ? Colors.red : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          // Notes
          if (_medicine!.medicine.notes != null) ...[
            const SizedBox(height: 24),
            Text(
              'Notes',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _medicine!.medicine.notes!,
              style: TextStyle(color: textColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    bool isWarning = false,
  }) {
    final color = isWarning ? Colors.orange : Theme.of(context).colorScheme.primary;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(AppLocalizations copy, bool isDark) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _addStock,
                icon: const Icon(Icons.add),
                label: Text(copy.medicineDetailAddStock),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton.icon(
                onPressed: _takeDose,
                icon: const Icon(Icons.medication),
                label: Text(copy.medicineDetailTakeDose),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
