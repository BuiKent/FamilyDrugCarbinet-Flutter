import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Drug Monograph Detail Screen - Detailed drug information from database
class DrugMonographDetailScreen extends StatefulWidget {
  const DrugMonographDetailScreen({
    super.key,
    required this.activeIngredient,
    this.monographId,
  });

  final String activeIngredient;
  final int? monographId;
  static const routeName = '/monograph';

  @override
  State<DrugMonographDetailScreen> createState() => _DrugMonographDetailScreenState();
}

class _DrugMonographDetailScreenState extends State<DrugMonographDetailScreen> {
  bool _isLoading = true;
  DrugMonograph? _monograph;
  final _drugService = DrugReferenceService();

  @override
  void initState() {
    super.initState();
    _loadMonograph();
  }

  Future<void> _loadMonograph() async {
    try {
      DrugMonograph? monograph;
      if (widget.monographId != null) {
        monograph = await _drugService.getMonographById(widget.monographId!);
      } else if (widget.activeIngredient.isNotEmpty) {
        monograph = await _drugService.getMonographByIngredient(widget.activeIngredient);
      }
      setState(() {
        _monograph = monograph;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading monograph: $e');
      setState(() => _isLoading = false);
    }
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
          _monograph?.activeIngredient ?? copy.monographDefaultTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildBody(copy, isDark, textColor),
    );
  }

  Widget _buildBody(AppLocalizations copy, bool isDark, Color textColor) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_monograph == null) return Center(child: Text(copy.monographNotFound, style: const TextStyle(color: Colors.grey)));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(isDark, textColor),
          const SizedBox(height: 16),
          if (_monograph!.indicationsSummary.isNotEmpty)
            _buildSection(copy.monographIndications, _monograph!.indicationsSummary, Icons.healing, isDark, textColor),
          if (_monograph!.commonSideEffects?.isNotEmpty == true)
            _buildSection(copy.monographSideEffects, _monograph!.commonSideEffects!, Icons.warning, isDark, textColor, iconColor: Colors.amber),
          if (_monograph!.safetySummary.isNotEmpty)
            _buildSection(copy.monographSafety, _monograph!.safetySummary, Icons.info, isDark, textColor, iconColor: Colors.blue),
          if (_monograph!.specialWarnings?.isNotEmpty == true)
            _buildSection(copy.monographWarnings, _monograph!.specialWarnings!, Icons.warning_amber, isDark, textColor, iconColor: Colors.red),
          // Dosage info
          if (_monograph!.maxSingleDoseMg != null || _monograph!.maxDailyDoseMg != null)
            _buildDosageSection(copy, isDark, textColor),
          const SizedBox(height: 16),
          _buildDisclaimerCard(copy, textColor),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [electricCyan.withValues(alpha: 0.2), electricCyan.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: electricCyan.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: electricCyan.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.science, color: electricCyan, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_monograph!.activeIngredient, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
                if (_monograph!.therapeuticClass.isNotEmpty)
                  Text(_monograph!.therapeuticClass, style: TextStyle(color: electricCyan, fontSize: 14)),
                if (_monograph!.tags?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _monograph!.tags!.split(';').take(3).map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: textColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(tag.trim(), style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.7))),
                      )).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content, IconData icon, bool isDark, Color textColor, {Color? iconColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 20, color: iconColor ?? electricCyan),
            const SizedBox(width: 8),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
          ]),
          const SizedBox(height: 12),
          Text(content, style: TextStyle(color: textColor.withValues(alpha: 0.8), height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildDosageSection(AppLocalizations copy, bool isDark, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: electricCyan.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.medication, size: 20, color: electricCyan),
            const SizedBox(width: 8),
            Text('Dosage', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
          ]),
          const SizedBox(height: 12),
          if (_monograph!.maxSingleDoseMg != null)
            _buildDosageRow('Max single dose: ${_monograph!.maxSingleDoseMg!.toStringAsFixed(0)}mg', textColor),
          if (_monograph!.maxDailyDoseMg != null)
            _buildDosageRow('Max daily dose: ${_monograph!.maxDailyDoseMg!.toStringAsFixed(0)}mg', textColor),
          if (_monograph!.minIntervalHours != null)
            _buildDosageRow('Min interval: ${_monograph!.minIntervalHours!.toStringAsFixed(0)}h', textColor),
          if (_monograph!.childMaxMgPerKg != null)
            _buildDosageRow('Child: ${_monograph!.childMaxMgPerKg!.toStringAsFixed(1)} mg/kg', textColor),
          if (_monograph!.elderlyMaxDailyMg != null)
            _buildDosageRow('Elderly max: ${_monograph!.elderlyMaxDailyMg!.toStringAsFixed(0)} mg/day', textColor),
        ],
      ),
    );
  }

  Widget _buildDosageRow(String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: textColor.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard(AppLocalizations copy, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.amber),
          const SizedBox(width: 12),
          Expanded(child: Text(copy.monographDisclaimer, style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.7)))),
        ],
      ),
    );
  }
}
