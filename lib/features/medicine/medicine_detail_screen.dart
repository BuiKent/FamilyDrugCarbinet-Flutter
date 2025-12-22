import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_ui.dart';
import '../../shared/widgets/glass_card.dart';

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
  FamilyMember? _owner;
  DrugMonograph? _monograph;
  List<DrugInteractionResult> _interactions = [];
  bool _isCheckingInteractions = true;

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
          // 1. Get Group
          final groups = await drugRef.getAllGroups();
          _group = groups.cast<MedicineGroup?>().firstWhere(
            (g) => g?.id == _medicine!.groupId,
            orElse: () => null,
          );

          // 2. Get Monograph
          final monographs = await drugRef.searchMonographs(_medicine!.name);
          if (monographs.isNotEmpty) {
            _monograph = monographs.first;
          }

          // 3. Get Owner if exists
          if (_inventory!.ownerMemberId != null) {
            final familyRepo = FamilyMemberRepository();
            _owner = await familyRepo.getById(_inventory!.ownerMemberId!);
          }

          // 4. Get Drug Interactions
          await _checkInteractions();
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
    
    final confirmed = await showGlassDialog<bool>(
      context: context,
      child: GlassConfirmDialog(
        title: copy.medicineDetailDeleteConfirm,
        message: copy.medicineDetailDeleteMessage(_medicine!.name),
        confirmText: copy.medicineDetailDelete,
        cancelText: copy.commonCancel,
        isDestructive: true,
      ),
    );
    
    if (confirmed == true) {
      try {
        final medicineRepo = MedicineRepository();
        await medicineRepo.deleteMedicine(_medicine!.id);
        if (mounted) Navigator.of(context).pop(); // Go back
      } catch (e) {
        debugPrint('Error deleting: $e');
      }
    }
  }

  Future<void> _checkInteractions() async {
    if (_medicine == null) return;
    setState(() => _isCheckingInteractions = true);
    try {
      final medicineRepo = MedicineRepository();
      final drugRef = DrugReferenceService();
      
      // Artificial delay to make the "Analysis" feel intelligent and visible to the user
      await Future.delayed(const Duration(milliseconds: 800));

      // Get all active ingredients in cabinet
      final allMedicine = await medicineRepo.getAllMedicines();
      
      final currentIngredients = _medicine!.name.split(' ').where((s) => s.length > 3).toList();
      if (currentIngredients.isEmpty) {
        setState(() => _isCheckingInteractions = false);
        return;
      }

      final allInteractions = await drugRef.getAllInteractions();
      final checker = DrugInteractionChecker(allInteractions);
      
      final results = <DrugInteractionResult>[];
      for (final other in allMedicine) {
        if (other.id == _medicine!.id) continue;
        
        // Find interactions between current medicine and other medicines in cabinet
        final interaction = checker.checkInteractions([_medicine!.name, other.name]);
        if (interaction.isNotEmpty) {
          results.addAll(interaction);
        }
      }
      
      setState(() {
        _interactions = results;
        _isCheckingInteractions = false;
      });
    } catch (e) {
      debugPrint('Error checking interactions: $e');
      setState(() => _isCheckingInteractions = false);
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
                  style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 16),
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
          const SizedBox(height: 24),

          // Family Warnings Section
          if (_owner != null || _monograph != null) ...[
            _buildSectionTitle(copy.detailFamilyWarnings, textColor),
            const SizedBox(height: 8),
            _buildFamilyWarnings(copy, textColor),
            const SizedBox(height: 24),
          ],

          // Drug Interactions Section
          _buildSectionTitle(copy.detailDrugInteractions, textColor),
          const SizedBox(height: 8),
          if (_isCheckingInteractions)
            _buildSmallAnalysisLoader('Analyzing interactions with your cabinet...', isDark)
          else if (_interactions.isNotEmpty)
            _buildInteractionsList(textColor)
          else
            _buildEmptySafetyState('No interactions detected with existing medicines.', isDark),
          const SizedBox(height: 24),

          // Drug Info / Monograph Section
          if (_monograph != null) ...[
            _buildSectionTitle(copy.detailDrugInfo, textColor),
            const SizedBox(height: 8),
            _buildMonographDetails(copy, textColor),
            const SizedBox(height: 24),
          ],

          // Notes
          if (_medicine!.notes != null && _medicine!.notes!.isNotEmpty) ...[
            _buildSectionTitle(copy.detailNotes, textColor),
            const SizedBox(height: 8),
            Text(_medicine!.notes!, style: TextStyle(color: textColor.withOpacity(0.8))),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    );
  }

  Widget _buildFamilyWarnings(AppLocalizations copy, Color textColor) {
    final warnings = <Widget>[];

    if (_owner != null && _medicine != null) {
      // Check allergy
      if (_owner!.allergies != null) {
        final allergies = _owner!.allergies!.toLowerCase();
        final name = _medicine!.name.toLowerCase();
        if (allergies.contains(name) || name.contains(allergies)) {
          warnings.add(_buildWarningTile(
            copy.warningAllergy(_owner!.name, _medicine!.name),
            Colors.red,
          ));
        }
      }

      // Check age-based warnings
      if (_owner!.isChild && !_medicine!.isForChildren) {
        warnings.add(_buildWarningTile(
          'Caution: This medicine is not marked as child-safe.',
          Colors.orange,
        ));
      }
      if (_owner!.isElderly) {
        warnings.add(_buildWarningTile(
          'Elderly: Monitor for dizziness or confusion with this medicine.',
          Colors.orange,
        ));
      }

      // Pregnancy/Breastfeeding
      if (_owner!.isPregnant) {
        warnings.add(_buildWarningTile(copy.warningPregnancy, Colors.red));
      }
      if (_owner!.isBreastfeeding) {
        warnings.add(_buildWarningTile(copy.warningBreastfeeding, Colors.orange));
      }
      
      // Liver/Kidney
      if (_owner!.hasLiverIssue) {
        warnings.add(_buildWarningTile(copy.warningLiver(_owner!.name), Colors.red));
      }
      if (_owner!.hasKidneyIssue) {
        warnings.add(_buildWarningTile(copy.warningKidney(_owner!.name), Colors.red));
      }
    }

    if (warnings.isEmpty) {
      return Text(
        'No specific risks found for ${_owner?.name ?? 'your profile'}.',
        style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 14),
      );
    }

    return Column(children: warnings);
  }

  Widget _buildWarningTile(String message, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallAnalysisLoader(String message, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySafetyState(String message, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 16),
          const SizedBox(width: 12),
          Text(
            message,
            style: const TextStyle(fontSize: 12, color: Colors.green),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionsList(Color textColor) {
    return Column(
      children: _interactions.map((inter) {
        final color = inter.severity == InteractionSeverity.high ? Colors.red : Colors.orange;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.swap_horiz, color: color, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Interacts with: ${inter.drugB}',
                        style: TextStyle(color: color, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  inter.description,
                  style: TextStyle(color: textColor.withOpacity(0.8), fontSize: 13),
                ),
                if (inter.recommendation.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Note: ${inter.recommendation}',
                    style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMonographDetails(AppLocalizations copy, Color textColor) {
    if (_monograph == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_monograph!.indicationsSummary.isNotEmpty)
          _buildMonographRow(copy.detailIndications, _monograph!.indicationsSummary, textColor),
        if (_monograph!.commonSideEffects != null)
          _buildMonographRow(copy.detailSideEffects, _monograph!.commonSideEffects!, textColor),
        if (_monograph!.safetySummary.isNotEmpty)
          _buildMonographRow(copy.detailSafetyNotes, _monograph!.safetySummary, textColor),
      ],
    );
  }


  Widget _buildMonographRow(String label, String content, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(content, style: TextStyle(color: textColor, fontSize: 14)),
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
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return showGlassDialog<bool>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  result.hasErrors ? Icons.error : Icons.warning_amber,
                  color: result.hasErrors ? Colors.red : Colors.orange,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    copy.safetyWarningTitle,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...allMessages.map((msg) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: result.errors.contains(msg) ? Colors.red : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getSafetyMessageText(copy, msg),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(copy.dialogCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassButton(
                    onPressed: () => Navigator.pop(context, true),
                    text: copy.safetyContinueAnyway,
                    containerColor: result.hasErrors ? Colors.red : primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<double?> _showQuantityDialog({
    required String title,
    required double maxQuantity,
  }) async {
    double quantity = 1;
    
    return showGlassDialog<double>(
      context: context,
      child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: quantity > 1
                          ? () => setDialogState(() => quantity--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline, size: 32),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        quantity.toStringAsFixed(0),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: quantity < maxQuantity
                          ? () => setDialogState(() => quantity++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline, size: 32),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(AppLocalizations.of(context)!.commonCancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassButton(
                        onPressed: () => Navigator.of(context).pop(quantity),
                        text: AppLocalizations.of(context)!.commonConfirm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
