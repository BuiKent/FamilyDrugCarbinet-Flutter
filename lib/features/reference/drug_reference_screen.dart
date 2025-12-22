import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../theme/app_colors.dart';

/// Drug Reference Screen - Browse drug monographs
class DrugReferenceScreen extends StatefulWidget {
  const DrugReferenceScreen({super.key});

  static const routeName = '/drug-reference';

  @override
  State<DrugReferenceScreen> createState() => _DrugReferenceScreenState();
}

class _DrugReferenceScreenState extends State<DrugReferenceScreen> {
  bool _isLoading = true;
  String _searchQuery = '';
  List<DrugMonograph> _allMonographs = [];
  List<DrugMonograph> _filteredMonographs = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final drugRef = DrugReferenceService();
      _allMonographs = await drugRef.getAllMonographs();
      _applySearch();
    } catch (e) {
      debugPrint('Error loading monographs: $e');
    }
    setState(() => _isLoading = false);
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredMonographs = _allMonographs;
    } else {
      final query = _searchQuery.toLowerCase();
      _filteredMonographs = _allMonographs.where((m) {
        return m.activeIngredient.toLowerCase().contains(query) ||
               m.therapeuticClass.toLowerCase().contains(query) ||
               (m.tags?.toLowerCase().contains(query) ?? false);
      }).toList();
    }
    setState(() {});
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
        title: Text(
          copy.drugRefTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) {
                _searchQuery = value;
                _applySearch();
              },
              decoration: InputDecoration(
                hintText: copy.drugRefSearch,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          
          // List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredMonographs.isEmpty
                    ? Center(child: Text(copy.drugRefEmpty, style: TextStyle(color: textColor.withValues(alpha: 0.5))))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredMonographs.length,
                        itemBuilder: (context, index) {
                          final monograph = _filteredMonographs[index];
                          return _MonographCard(
                            monograph: monograph,
                            isDark: isDark,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MonographDetailScreen(monograph: monograph),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _MonographCard extends StatelessWidget {
  final DrugMonograph monograph;
  final bool isDark;
  final VoidCallback onTap;

  const _MonographCard({
    required this.monograph,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.medication_liquid, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monograph.activeIngredient,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      monograph.therapeuticClass,
                      style: TextStyle(
                        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.3)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Monograph Detail Screen
class MonographDetailScreen extends StatelessWidget {
  final DrugMonograph monograph;

  const MonographDetailScreen({super.key, required this.monograph});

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
          monograph.activeIngredient,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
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
                    monograph.activeIngredient,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    monograph.therapeuticClass,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Indications
            _buildSection(
              title: copy.drugRefIndications,
              content: monograph.indicationsSummary,
              icon: Icons.healing,
              isDark: isDark,
              textColor: textColor,
            ),
            
            // Safety
            _buildSection(
              title: copy.drugRefSafety,
              content: monograph.safetySummary,
              icon: Icons.shield,
              isDark: isDark,
              textColor: textColor,
            ),
            
            // Side effects
            if (monograph.commonSideEffects != null)
              _buildSection(
                title: copy.drugRefSideEffects,
                content: monograph.commonSideEffects!,
                icon: Icons.warning_amber_rounded,
                isDark: isDark,
                textColor: textColor,
                color: Colors.orange,
              ),
            
            // Warnings
            if (monograph.specialWarnings != null)
              _buildSection(
                title: copy.drugRefWarnings,
                content: monograph.specialWarnings!,
                icon: Icons.error_outline,
                isDark: isDark,
                textColor: textColor,
                color: Colors.red,
              ),
            
            // Dosing info
            if (monograph.maxDailyDoseMg != null) ...[
              const SizedBox(height: 16),
              Text(
                copy.drugRefDosing,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),
              _buildDosingTable(copy, isDark),
            ],
            
            // Tags
            if (monograph.tagList.isNotEmpty) ...[
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: monograph.tagList.map((tag) => 
                  Chip(
                    label: Text(tag),
                    backgroundColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
                  )
                ).toList(),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    required IconData icon,
    required bool isDark,
    required Color textColor,
    Color? color,
  }) {
    color ??= isDark ? Colors.white : Colors.black;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color.withValues(alpha: 0.7), size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(color: textColor.withValues(alpha: 0.8), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDosingTable(AppLocalizations copy, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          if (monograph.maxSingleDoseMg != null)
            _buildDosingRow(copy.drugRefMaxSingle, '${monograph.maxSingleDoseMg!.toStringAsFixed(0)} mg', isDark),
          if (monograph.maxDailyDoseMg != null)
            _buildDosingRow(copy.drugRefMaxDaily, '${monograph.maxDailyDoseMg!.toStringAsFixed(0)} mg', isDark),
          if (monograph.minIntervalHours != null)
            _buildDosingRow(copy.drugRefMinInterval, '${monograph.minIntervalHours!.toStringAsFixed(0)} ${copy.commonHours}', isDark),
          if (monograph.childMaxMgPerKg != null)
            _buildDosingRow(copy.drugRefChildMax, '${monograph.childMaxMgPerKg!.toStringAsFixed(1)} mg/kg', isDark),
        ],
      ),
    );
  }

  Widget _buildDosingRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
