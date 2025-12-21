import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../drug_reference/drug_monograph_detail_screen.dart';

/// Unified Search Screen - Global search for medicines and drug reference
class UnifiedSearchScreen extends StatefulWidget {
  const UnifiedSearchScreen({super.key});

  static const routeName = '/search';

  @override
  State<UnifiedSearchScreen> createState() => _UnifiedSearchScreenState();
}

class _UnifiedSearchScreenState extends State<UnifiedSearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final _drugService = DrugReferenceService();
  final _medicineRepo = MedicineRepository();
  
  Timer? _debounce;
  String _query = '';
  List<Medicine> _cabinetResults = [];
  List<DrugMonograph> _referenceResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _query = '';
        _cabinetResults = [];
        _referenceResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _query = query;
    });

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final currentQuery = query.trim();
      setState(() => _isSearching = true);

      try {
        // Parallel execution
        final results = await Future.wait([
          _medicineRepo.searchMedicines(currentQuery),
          _drugService.searchMonographs(currentQuery),
        ]);

        // Guard against out-of-order results
        if (query != _searchController.text) return;

        setState(() {
          _cabinetResults = results[0] as List<Medicine>;
          _referenceResults = results[1] as List<DrugMonograph>;
          _isSearching = false;
        });
      } catch (e) {
        if (query != _searchController.text) return;
        setState(() => _isSearching = false);
      }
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
          icon: Icon(Icons.close, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          autofocus: true,
          decoration: InputDecoration(
            hintText: copy.searchUnifiedPlaceholder,
            border: InputBorder.none,
            hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
          ),
          style: TextStyle(color: textColor),
          onChanged: _performSearch,
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, color: textColor),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            ),
        ],
      ),
      body: _buildBody(copy, isDark, textColor),
    );
  }

  Widget _buildBody(AppLocalizations copy, bool isDark, Color textColor) {
    if (_query.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: textColor.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(copy.searchUnifiedHint, style: TextStyle(color: textColor.withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    if (_isSearching) return const Center(child: CircularProgressIndicator());

    if (_cabinetResults.isEmpty && _referenceResults.isEmpty) {
      return Center(child: Text(copy.searchNoResults, style: const TextStyle(color: Colors.grey)));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_cabinetResults.isNotEmpty) ...[
          Text(copy.searchInCabinet(_cabinetResults.length), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
          const SizedBox(height: 12),
          ..._cabinetResults.map((m) => _buildMedicineItem(m, isDark, textColor)),
          const SizedBox(height: 24),
        ],
        if (_referenceResults.isNotEmpty) ...[
          Text(copy.searchFromReference, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
          const SizedBox(height: 12),
          ..._referenceResults.map((m) => _buildMonographItem(m, isDark, textColor)),
        ],
      ],
    );
  }

  Widget _buildMedicineItem(Medicine medicine, bool isDark, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          // Navigate to medicine detail
          Navigator.pushNamed(context, '/medicine/detail', arguments: {'medicineId': medicine.id});
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15), 
                  borderRadius: BorderRadius.circular(8)
                ),
                child: Icon(Icons.medication, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medicine.name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    if (medicine.strength?.isNotEmpty == true)
                      Text(medicine.strength!, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.secondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: textColor.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonographItem(DrugMonograph monograph, bool isDark, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DrugMonographDetailScreen(
                activeIngredient: monograph.activeIngredient,
                monographId: monograph.id,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withValues(alpha: 0.15), 
                  borderRadius: BorderRadius.circular(8)
                ),
                child: const Icon(Icons.science, color: Colors.deepPurple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(monograph.activeIngredient, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    Text(monograph.therapeuticClass, style: TextStyle(fontSize: 12, color: Colors.deepPurple.withValues(alpha: 0.8))),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: textColor.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }
}
