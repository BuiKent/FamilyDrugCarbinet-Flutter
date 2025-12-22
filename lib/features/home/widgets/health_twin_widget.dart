import 'package:flutter/material.dart';
import '../../../core/core.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_dimensions.dart';

/// Health Twin Widget - Shows cabinet medicine completeness score
class HealthTwinWidget extends StatefulWidget {
  const HealthTwinWidget({super.key, this.isCompact = false});

  final bool isCompact;

  @override
  State<HealthTwinWidget> createState() => _HealthTwinWidgetState();
}

class _HealthTwinWidgetState extends State<HealthTwinWidget> {
  bool _isLoading = true;
  HealthTwinAnalysis? _analysis;

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    setState(() => _isLoading = true);
    try {
      final memberRepo = FamilyMemberRepository();
      final medicineRepo = MedicineRepository();
      final cabinetRepo = CabinetRepository();
      final drugService = DrugReferenceService();
      
      final members = await memberRepo.getAll();
      final cabinets = await cabinetRepo.getAll();
      
      // Get inventory from first cabinet (default)
      List<MedicineWithInventory> inventory = [];
      if (cabinets.isNotEmpty) {
        inventory = await medicineRepo.getMedicinesWithInventory(cabinets.first.id);
      }
      
      _analysis = HealthTwinHelper.analyzeFamily(
        members: members,
        currentInventory: inventory,
        // Uses default rules from HealthTwinHelper.getDefaultRules()
      );
    } catch (e) {
      debugPrint('Error loading HealthTwin analysis: $e');
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return const SizedBox.shrink();
    }

    if (_analysis == null) {
      return const SizedBox.shrink();
    }

    final score = _analysis!.overallScore;
    final missingCount = _analysis!.missingCount;

    // Color based on score
    Color scoreColor;
    if (score >= 80) {
      scoreColor = Colors.green;
    } else if (score >= 50) {
      scoreColor = Colors.orange;
    } else {
      scoreColor = Colors.red;
    }

    if (widget.isCompact) {
      return _buildCompactLayout(score, scoreColor, isDark);
    }

    return Container(
      margin: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scoreColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Score circle
          SizedBox(
            width: AppSpacing.xxxl,
            height: AppSpacing.xxxl,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 5,
                  backgroundColor: scoreColor.withValues(alpha: 0.2),
                  color: scoreColor,
                ),
                Center(
                  child: Text(
                    '$score%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: scoreColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.healthTwinTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? textWhite : lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  missingCount > 0
                      ? copy.healthTwinMissing(missingCount)
                      : copy.healthTwinComplete,
                  style: TextStyle(
                    fontSize: 13,
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          // Critical missing indicator
          if (_analysis!.criticalMissing.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber, size: AppIconSize.tiny, color: Colors.red),
                  const SizedBox(width: 4),
                  Text(
                    '${_analysis!.criticalMissing.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout(int score, Color scoreColor, bool isDark) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        children: [
          Center(
            child: SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                value: score / 100,
                strokeWidth: 4,
                backgroundColor: scoreColor.withValues(alpha: 0.15),
                color: scoreColor,
              ),
            ),
          ),
          Center(
            child: Text(
              '$score%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: scoreColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
