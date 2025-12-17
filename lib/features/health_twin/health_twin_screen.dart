import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Recommendation status
enum RecommendationStatus { fulfilled, partial, missing }

/// Priority level
enum Priority { high, medium, low }

/// Medicine recommendation
class MedicineRecommendation {
  final String ruleId;
  final List<String> recommendedIngredients;
  final Priority priority;
  final String reason;
  final RecommendationStatus status;
  final List<String> matchedMemberNames;
  final List<String> existingMedicines;
  final List<String> missingMedicines;

  MedicineRecommendation({
    required this.ruleId,
    required this.recommendedIngredients,
    required this.priority,
    required this.reason,
    required this.status,
    this.matchedMemberNames = const [],
    this.existingMedicines = const [],
    this.missingMedicines = const [],
  });
}

/// Health analysis result
class HealthAnalysis {
  final int healthScore;
  final int fulfilledCount;
  final int partialCount;
  final int missingCount;
  final List<MedicineRecommendation> criticalMissing;
  final List<MedicineRecommendation> otherRecommendations;

  HealthAnalysis({
    required this.healthScore,
    required this.fulfilledCount,
    required this.partialCount,
    required this.missingCount,
    required this.criticalMissing,
    required this.otherRecommendations,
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
  HealthAnalysis? _analysis;
  final _drugService = DrugReferenceService();
  final _medicineRepo = MedicineRepository();

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    try {
      // Get family health summary (simplified - you'd get this from FamilyMemberRepository)
      final familySummary = <String, dynamic>{
        'hasChildUnder6': false,
        'hasChildUnder12': false,
        'hasElderly': false,
        'hasPregnant': false,
        'hasBreastfeeding': false,
        'hasLiverIssue': false,
        'hasKidneyIssue': false,
        'chronicConditions': <String>[],
      };

      // Get relevant rules based on family
      final rules = await _drugService.getRelevantRules(familySummary);
      
      // Get current medicines in cabinet
      final medicines = await _medicineRepo.getAllMedicines();
      final medicineNames = medicines.map((m) => m.name.toLowerCase()).toSet();

      // Analyze each rule
      final recommendations = <MedicineRecommendation>[];
      
      for (final rule in rules) {
        final ingredients = rule.recommendedIngredients.split(',').map((s) => s.trim()).toList();
        final existing = <String>[];
        final missing = <String>[];
        
        for (final ing in ingredients) {
          if (medicineNames.any((name) => name.contains(ing.toLowerCase()))) {
            existing.add(ing);
          } else {
            missing.add(ing);
          }
        }
        
        final status = missing.isEmpty 
            ? RecommendationStatus.fulfilled 
            : existing.isEmpty 
                ? RecommendationStatus.missing 
                : RecommendationStatus.partial;
                
        final priority = rule.priority == 'HIGH' ? Priority.high 
            : rule.priority == 'MEDIUM' ? Priority.medium : Priority.low;

        recommendations.add(MedicineRecommendation(
          ruleId: rule.ruleId,
          recommendedIngredients: ingredients,
          priority: priority,
          reason: rule.reason,
          status: status,
          existingMedicines: existing,
          missingMedicines: missing,
          matchedMemberNames: ['Family'],
        ));
      }

      // Calculate stats
      final fulfilled = recommendations.where((r) => r.status == RecommendationStatus.fulfilled).length;
      final partial = recommendations.where((r) => r.status == RecommendationStatus.partial).length;
      final missingCount = recommendations.where((r) => r.status == RecommendationStatus.missing).length;
      
      final total = recommendations.length;
      final score = total > 0 ? ((fulfilled + partial * 0.5) / total * 100).round() : 100;

      // Separate critical and other
      final critical = recommendations.where((r) => r.status == RecommendationStatus.missing && r.priority == Priority.high).toList();
      final other = recommendations.where((r) => r.status != RecommendationStatus.fulfilled).where((r) => !critical.contains(r)).toList();

      setState(() {
        _analysis = HealthAnalysis(
          healthScore: score,
          fulfilledCount: fulfilled,
          partialCount: partial,
          missingCount: missingCount,
          criticalMissing: critical,
          otherRecommendations: other,
        );
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading health analysis: $e');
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
          copy.healthTwinTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildBody(copy, isDark, textColor),
    );
  }

  Widget _buildBody(AppLocalizations copy, bool isDark, Color textColor) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_analysis == null) {
      return Center(
        child: Text(copy.healthTwinEmpty, style: TextStyle(color: textColor.withValues(alpha: 0.6))),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScoreCard(copy, isDark, textColor),
          const SizedBox(height: 24),
          if (_analysis!.criticalMissing.isNotEmpty) ...[
            Text('⚠️ Urgent - Need to Buy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 12),
            ..._analysis!.criticalMissing.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRecommendationCard(copy, rec, isDark, textColor),
            )),
            const SizedBox(height: 16),
          ],
          if (_analysis!.otherRecommendations.isNotEmpty) ...[
            Text('Other Recommendations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 12),
            ..._analysis!.otherRecommendations.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRecommendationCard(copy, rec, isDark, textColor),
            )),
          ],
          if (_analysis!.criticalMissing.isEmpty && _analysis!.otherRecommendations.isEmpty)
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Icon(Icons.check_circle, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  Text('Fully stocked!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(AppLocalizations copy, bool isDark, Color textColor) {
    final score = _analysis!.healthScore;
    final scoreColor = score >= 80 ? Colors.green : score >= 50 ? Colors.amber : Colors.red;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scoreColor.withValues(alpha: 0.2), scoreColor.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scoreColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text('Family Health Score', style: TextStyle(fontSize: 16, color: textColor.withValues(alpha: 0.7))),
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120, height: 120,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 12,
                  backgroundColor: scoreColor.withValues(alpha: 0.2),
                  color: scoreColor,
                ),
              ),
              Text(
                '$score%',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: scoreColor),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(Icons.check_circle, _analysis!.fulfilledCount.toString(), 'Have', Colors.green, textColor),
              _buildStatItem(Icons.warning, _analysis!.partialCount.toString(), 'Partial', Colors.amber, textColor),
              _buildStatItem(Icons.error, _analysis!.missingCount.toString(), 'Missing', Colors.red, textColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String count, String label, Color color, Color textColor) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
        Text(label, style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.6))),
      ],
    );
  }

  Widget _buildRecommendationCard(AppLocalizations copy, MedicineRecommendation rec, bool isDark, Color textColor) {
    final statusColor = rec.status == RecommendationStatus.fulfilled
        ? Colors.green
        : rec.status == RecommendationStatus.partial
            ? Colors.amber
            : Colors.red;

    final priorityText = rec.priority == Priority.high
        ? 'HIGH PRIORITY'
        : rec.priority == Priority.medium
            ? 'MEDIUM'
            : 'LOW';

    final statusText = rec.status == RecommendationStatus.fulfilled
        ? 'In Stock'
        : rec.status == RecommendationStatus.partial
            ? 'Low Stock'
            : 'Missing';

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
                child: Text(statusText, style: TextStyle(fontSize: 12, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            rec.recommendedIngredients.join(', '),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
          ),
          const SizedBox(height: 4),
          Text(rec.reason, style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.7))),
          if (rec.missingMedicines.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Need to buy:', style: const TextStyle(fontSize: 12, color: Colors.red)),
                    Text(rec.missingMedicines.join(', '), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textColor)),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add-medicine');
                  },
                  icon: Icon(Icons.add, color: electricCyan),
                ),
              ],
            ),
          ],
          if (rec.existingMedicines.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Already have: ${rec.existingMedicines.join(', ')}',
              style: const TextStyle(fontSize: 12, color: Colors.green),
            ),
          ],
        ],
      ),
    );
  }
}
