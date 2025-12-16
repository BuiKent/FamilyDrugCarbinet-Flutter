import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Drug Monograph Detail Screen - Detailed drug information
class DrugMonographDetailScreen extends StatefulWidget {
  const DrugMonographDetailScreen({
    super.key,
    required this.activeIngredient,
  });

  final String activeIngredient;
  static const routeName = '/monograph';

  @override
  State<DrugMonographDetailScreen> createState() =>
      _DrugMonographDetailScreenState();
}

class _DrugMonographDetailScreenState extends State<DrugMonographDetailScreen> {
  bool _isLoading = true;
  DrugMonograph? _monograph;

  @override
  void initState() {
    super.initState();
    _loadMonograph();
  }

  Future<void> _loadMonograph() async {
    try {
      final drugRef = DrugReferenceService();
      final monograph = await drugRef.getMonographByName(widget.activeIngredient);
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
          _monograph?.name ?? copy.monographDefaultTitle,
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

    if (_monograph == null) {
      return Center(
        child: Text(
          copy.monographNotFound,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card with name and basic info
          _buildHeaderCard(isDark, textColor),
          const SizedBox(height: 16),

          // Indications
          if (_monograph!.indications != null)
            _buildSection(
              copy.monographIndications,
              _monograph!.indications!,
              Icons.healing,
              isDark,
              textColor,
            ),

          // Side effects
          if (_monograph!.sideEffects != null)
            _buildSection(
              copy.monographSideEffects,
              _monograph!.sideEffects!,
              Icons.warning,
              isDark,
              textColor,
              iconColor: Colors.amber,
            ),

          // Safety notes
          if (_monograph!.safetyNotes != null)
            _buildSection(
              copy.monographSafety,
              _monograph!.safetyNotes!,
              Icons.info,
              isDark,
              textColor,
              iconColor: Colors.blue,
            ),

          // Warnings
          if (_monograph!.warnings != null)
            _buildSection(
              copy.monographWarnings,
              _monograph!.warnings!,
              Icons.warning_amber,
              isDark,
              textColor,
              iconColor: Colors.red,
            ),

          const SizedBox(height: 16),

          // Disclaimer
          Container(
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
                Expanded(
                  child: Text(
                    copy.monographDisclaimer,
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),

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
          colors: [
            electricCyan.withValues(alpha: 0.2),
            electricCyan.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: electricCyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: electricCyan.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.science, color: electricCyan, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _monograph!.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    if (_monograph!.therapeuticClass != null)
                      Text(
                        _monograph!.therapeuticClass!,
                        style: TextStyle(
                          color: electricCyan,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String title,
    String content,
    IconData icon,
    bool isDark,
    Color textColor, {
    Color? iconColor,
  }) {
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
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor ?? electricCyan),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
