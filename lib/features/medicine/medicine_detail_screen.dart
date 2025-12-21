import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';

/// Medicine Detail Screen - Shows medicine info with actions
class MedicineDetailScreen extends StatefulWidget {
  const MedicineDetailScreen({super.key, this.inventoryId});

  final int? inventoryId;
  static const routeName = '/medicine/detail';

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  bool _isLoading = true;
  InventoryItem? _inventory;
  Medicine? _medicine;
  MedicineGroup? _group;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (widget.inventoryId == null) return;
    
    setState(() => _isLoading = true);
    try {
      final medicineRepo = MedicineRepository();
      final drugRef = DrugReferenceService();
      
      _inventory = await medicineRepo.getInventoryById(widget.inventoryId!);
      if (_inventory != null) {
        _medicine = await medicineRepo.getMedicineById(_inventory!.medicineId);
        if (_medicine != null) {
          final groups = await drugRef.getAllGroups();
          _group = groups.cast<MedicineGroup?>().firstWhere(
            (g) => g?.id == _medicine!.groupId,
            orElse: () => null,
          );
        }
      }
    } catch (e) {
      debugPrint('Error loading medicine: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _takeDose() async {
    if (_inventory == null || _medicine == null) return;
    
    final quantity = await _showQuantityDialog(
      title: 'Take Dose',
      maxQuantity: _inventory!.quantity,
    );
    
    if (quantity != null && quantity > 0) {
      // Get monograph for safety check
      DrugMonograph? monograph;
      try {
        final drugRef = DrugReferenceService();
        final monographs = await drugRef.searchMonographs(_medicine!.name);
        if (monographs.isNotEmpty) {
          monograph = monographs.first;
        }
      } catch (e) {
        debugPrint('Error loading monograph: $e');
      }
      
      // Get recent usage logs
      List<UsageLog> recentLogs = [];
      try {
        final historyRepo = HistoryRepository();
        recentLogs = await historyRepo.getByMedicine(_medicine!.id);
      } catch (e) {
        debugPrint('Error loading logs: $e');
      }
      
      // Run safety check
      final safetyResult = DoseSafetyChecker.checkDoseSafety(
        monograph: monograph,
        proposedDoseMg: quantity,
        recentLogs: recentLogs,
      );
      
      // Show warning dialog if issues found
      if (safetyResult.hasErrors || safetyResult.hasWarnings) {
        final proceed = await _showSafetyWarningDialog(safetyResult);
        if (proceed != true) return;
      }
      
      try {
        final historyRepo = HistoryRepository();
        final medicineRepo = MedicineRepository();
        
        // Record usage
        await historyRepo.logDose(
          medicineId: _medicine!.id,
          amount: quantity,
          unit: _inventory!.unit,
        );
        
        // Update inventory
        await medicineRepo.updateQuantity(
          _inventory!.id,
          _inventory!.quantity - quantity,
        );
        
        _loadData();
      } catch (e) {
        debugPrint('Error taking dose: $e');
      }
    }
  }

  Future<void> _addStock() async {
    if (_inventory == null) return;
    
    final quantity = await _showQuantityDialog(
      title: 'Add Stock',
      maxQuantity: 999,
    );
    
    if (quantity != null && quantity > 0) {
      try {
        final medicineRepo = MedicineRepository();
        
        await medicineRepo.updateQuantity(
          _inventory!.id,
          _inventory!.quantity + quantity,
        );
        
        _loadData();
      } catch (e) {
        debugPrint('Error adding stock: $e');
      }
    }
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
        await medicineRepo.deleteMedicine(_medicine!.id);
        if (mounted) Navigator.of(context).of(context).pop(); // Go back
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

    return GlassScaffold(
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
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _deleteMedicine,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_inventory == null || _medicine == null)
              ? Center(child: Text('Medicine not found', style: TextStyle(color: textColor)))
              : _buildContent(copy, isDark, textColor),
      bottomNavigationBar: (_inventory != null && _medicine != null)
          ? _buildBottomActions(copy)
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
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _medicine!.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_medicine!.form}${_medicine!.strength != null ? ' • ${_medicine!.strength}' : ''}',
                  style: TextStyle(color: textColor.withValues(alpha: 0.7), fontSize: 16),
                ),
                if (_group != null) ...[
                  const SizedBox(height: 8),
                  Chip(label: Text(_group!.label)),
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
                  value: '${_inventory!.quantity.toStringAsFixed(0)} ${_inventory!.unit}',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.calendar_today_rounded,
                  label: copy.medicineDetailExpiry,
                  value: _inventory!.expiryDate != null
                      ? '${_inventory!.expiryDate!.day}/${_inventory!.expiryDate!.month}/${_inventory!.expiryDate!.year}'
                      : 'N/A',
                  isDark: isDark,
                  isWarning: _inventory!.isExpired || _inventory!.isExpiringSoon,
                ),
              ),
            ],
          ),
          
          // Expiry warning
          if (_inventory!.isExpired || _inventory!.isExpiringSoon) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (_inventory!.isExpired ? Colors.red : Colors.orange).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: _inventory!.isExpired ? Colors.red : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _inventory!.isExpired ? copy.medicineDetailExpired : copy.medicineDetailExpiringSoon,
                    style: TextStyle(
                      color: _inventory!.isExpired ? Colors.red : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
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
          Text(label, style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6), fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBottomActions(AppLocalizations copy) {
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSafetyMessageText(AppLocalizations copy, SafetyMessage msg) {
    switch (msg.type) {
      case SafetyMessageType.exceedsSingleDose:
        return copy.safetyExceedsSingleDose(msg.args.isNotEmpty ? msg.args[0] : '?');
      case SafetyMessageType.exceedsDailyDose:
        return copy.safetyExceedsDailyDose(msg.args.isNotEmpty ? msg.args[0] : '?');
      case SafetyMessageType.intervalTooShort:
        return copy.safetyIntervalTooShort(
          msg.args.isNotEmpty ? msg.args[0] : '?',
          msg.args.length > 1 ? msg.args[1] : '?',
        );
      case SafetyMessageType.exceedsChildDose:
        return copy.safetyExceedsChildDose(msg.args.length > 2 ? msg.args[2] : '?');
      case SafetyMessageType.exceedsElderlyDose:
        return copy.safetyExceedsElderlyDose(msg.detailArgs.isNotEmpty ? msg.detailArgs[0] : '?');
      case SafetyMessageType.missingWeight:
        return copy.safetyMissingWeight(msg.args.isNotEmpty ? msg.args[0] : '?');
      case SafetyMessageType.noMonograph:
        return copy.safetyNoMonograph;
      case SafetyMessageType.generalWarning:
        return msg.args.isNotEmpty ? msg.args[0] : 'Warning';
    }
  }

  Future<bool?> _showSafetyWarningDialog(SafetyCheckResult result) {
    final copy = AppLocalizations.of(context)!;
    final allMessages = [...result.errors, ...result.warnings];
    
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              result.hasErrors ? Icons.error : Icons.warning_amber,
              color: result.hasErrors ? Colors.red : Colors.orange,
            ),
            const SizedBox(width: 8),
            Text(copy.safetyWarningTitle),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: allMessages.map((msg) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: result.errors.contains(msg) ? Colors.red : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_getSafetyMessageText(copy, msg)),
                ),
              ],
            ),
          )).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(copy.safetyWarningCancel),
          ),
          if (!result.hasErrors)
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(copy.safetyWarningProceed),
            ),
        ],
      ),
    );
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
                    _inventory?.unit ?? '',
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

  @override
  void dispose() {
    super.dispose();
  }
}
