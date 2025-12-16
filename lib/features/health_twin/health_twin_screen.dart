import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Health Twin analysis result
class HealthTwinAnalysis {
  final int overallScore;
  final int fulfilledCount;
  final int partialCount;
  final int missingCount;
  final List<MedicineRecommendation> recommendations;
  final List<MedicineRecommendation> criticalMissing;

  HealthTwinAnalysis({
    required this.overallScore,
    required this.fulfilledCount,
    required this.partialCount,
    required this.missingCount,
    required this.recommendations,
    required this.criticalMissing,
  });
}

/// Medicine recommendation status
enum RecommendationStatus { fulfilled, partial, missing }

/// Priority level
enum Priority { high, medium, low }

/// Medicine recommendation
class MedicineRecommendation {
  final List<String> recommendedIngredients;
  final String reason;
  final RecommendationStatus status;
  final Priority priority;
  final List<String> matchedMemberNames;
  final List<String> existingMedicines;
  final List<String> missingMedicines;

  MedicineRecommendation({
    required this.recommendedIngredients,
    required this.reason,
    required this.status,
    required this.priority,
    this.matchedMemberNames = const [],
    this.existingMedicines = const [],
    this.missingMedicines = const [],
  });
}

/// Health Twin Screen - Smart medicine recommendations based on family profiles
class HealthTwinScreen extends StatefulWidget {
  const HealthTwinScreen({super.key});

  static const routeName = '/health-twin';

  @override
  State<HealthTwinScreen> createState() => _HealthTwinScreenState();
}

class _HealthTwinScreenState extends State<HealthTwinScreen> {
  bool _isLoading = true;
  HealthTwinAnalysis? _analysis;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Simulate loading and analysis
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Demo data
    setState(() {
      _analysis = HealthTwinAnalysis(
        overallScore: 65,
        fulfilledCount: 4,
        partialCount: 2,
        missingCount: 3,
        recommendations: [
          MedicineRecommendation(
            recommendedIngredients: ['Paracetamol', 'Ibuprofen'],
            reason: 'Essential pain and fever relief for family',
            status: RecommendationStatus.fulfilled,
            priority: Priority.high,
            matchedMemberNames: ['Family'],
            existingMedicines: ['Panadol', 'Advil'],
            missingMedicines: [],
          ),
          MedicineRecommendation(
            recommendedIngredients: ['Vitamin C', 'Vitamin D'],
            reason: 'Immune support for all ages',
            status: RecommendationStatus.partial,
            priority: Priority.medium,
            matchedMemberNames: ['Children', 'Adults'],
            existingMedicines: ['Vitamin C 1000mg'],
            missingMedicines: ['Vitamin D'],
          ),
          MedicineRecommendation(
            recommendedIngredients: ['Antihistamine'],
            reason: 'Allergy relief during season changes',
            status: RecommendationStatus.missing,
            priority: Priority.high,
            matchedMemberNames: ['Son', 'Daughter'],
            existingMedicines: [],
            missingMedicines: ['Cetirizine', 'Loratadine'],
          ),
        ],
        criticalMissing: [
          MedicineRecommendation(
            recommendedIngredients: ['Antihistamine'],
            reason: 'Allergy relief during season changes',
            status: RecommendationStatus.missing,
            priority: Priority.high,
            matchedMemberNames: ['Son', 'Daughter'],
            existingMedicines: [],
            missingMedicines: ['Cetirizine', 'Loratadine'],
          ),
        ],
      );
      _isLoading = false;
    });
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
          copy.healthTwinTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(copy, isDark, textColor),
    );
  }

  Widget _buildBody(AppLocalizations copy, bool isDark, Color textColor) {
    if (_analysis == null || _analysis!.recommendations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.family_restroom,
              size: 64,
              color: textColor.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              copy.healthTwinEmpty,
              style: TextStyle(color: textColor.withValues(alpha: 0.6)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Score Card
        _buildScoreCard(copy, isDark, textColor),
        const SizedBox(height: 16),

        // Critical Missing
        if (_analysis!.criticalMissing.isNotEmpty) ...[
          Text(
            copy.healthTwinUrgent,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          ..._analysis!.criticalMissing.map((rec) =>
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRecommendationCard(copy, rec, isDark, textColor),
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Other Recommendations
        if (_analysis!.recommendations.where((r) => !_analysis!.criticalMissing.contains(r)).isNotEmpty) ...[
          Text(
            copy.healthTwinOther,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          ..._analysis!.recommendations
              .where((r) => !_analysis!.criticalMissing.contains(r))
              .map((rec) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildRecommendationCard(copy, rec, isDark, textColor),
                ),
              ),
        ],

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildScoreCard(AppLocalizations copy, bool isDark, Color textColor) {
    final score = _analysis!.overallScore;
    final scoreColor = score >= 80
        ? Colors.green
        : score >= 50
            ? Colors.amber
            : Colors.red;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            scoreColor.withValues(alpha: 0.15),
            scoreColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: scoreColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            copy.healthTwinScoreTitle,
            style: TextStyle(
              fontSize: 14,
              color: textColor.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '/ 100',
                  style: TextStyle(
                    fontSize: 18,
                    color: textColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(
                Icons.check_circle,
                _analysis!.fulfilledCount.toString(),
                copy.healthTwinFulfilled,
                Colors.green,
                textColor,
              ),
              _buildStatItem(
                Icons.warning,
                _analysis!.partialCount.toString(),
                copy.healthTwinPartial,
                Colors.amber,
                textColor,
              ),
              _buildStatItem(
                Icons.error,
                _analysis!.missingCount.toString(),
                copy.healthTwinMissing,
                Colors.red,
                textColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String count,
    String label,
    Color color,
    Color textColor,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        Text(
          count,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: textColor.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(
    AppLocalizations copy,
    MedicineRecommendation rec,
    bool isDark,
    Color textColor,
  ) {
    final statusColor = rec.status == RecommendationStatus.fulfilled
        ? Colors.green
        : rec.status == RecommendationStatus.partial
            ? Colors.amber
            : Colors.red;

    final priorityText = rec.priority == Priority.high
        ? copy.healthTwinPriorityHigh
        : rec.priority == Priority.medium
            ? copy.healthTwinPriorityMedium
            : copy.healthTwinPriorityLow;

    final statusText = rec.status == RecommendationStatus.fulfilled
        ? copy.healthTwinStatusFulfilled
        : rec.status == RecommendationStatus.partial
            ? copy.healthTwinStatusPartial
            : copy.healthTwinStatusMissing;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(priorityText, style: const TextStyle(fontSize: 12)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(fontSize: 12, color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Ingredients
          Text(
            rec.recommendedIngredients.join(', '),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),

          // Reason
          Text(
            rec.reason,
            style: TextStyle(
              fontSize: 12,
              color: textColor.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),

          // Members
          Row(
            children: [
              Icon(Icons.person, size: 14, color: textColor.withValues(alpha: 0.5)),
              const SizedBox(width: 4),
              Text(
                rec.matchedMemberNames.join(', '),
                style: TextStyle(
                  fontSize: 12,
                  color: textColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),

          // Missing medicines
          if (rec.missingMedicines.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      copy.healthTwinNeedBuy,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                    Text(
                      rec.missingMedicines.join(', '),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    // TODO: Navigate to add medicine
                  },
                  icon: Icon(Icons.add, color: electricCyan),
                ),
              ],
            ),
          ],

          // Existing medicines
          if (rec.existingMedicines.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              copy.alreadyHave(rec.existingMedicines.join(', ')),
              style: const TextStyle(fontSize: 12, color: Colors.green),
            ),
          ],
        ],
      ),
    );
  }
}
