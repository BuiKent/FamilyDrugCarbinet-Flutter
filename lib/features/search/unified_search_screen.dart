import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Simple result item
class _SearchResult {
  final int id;
  final String name;
  final String? subtitle;
  final bool isFromCabinet;
  
  _SearchResult({required this.id, required this.name, this.subtitle, required this.isFromCabinet});
}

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
  
  String _query = '';
  List<_SearchResult> _cabinetResults = [];
  List<_SearchResult> _referenceResults = [];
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
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _query = '';
        _cabinetResults = [];
        _referenceResults = [];
      });
      return;
    }

    setState(() {
      _query = query;
      _isSearching = true;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    // Demo results
    final lowerQuery = query.toLowerCase();
    setState(() {
      _cabinetResults = [
        if (lowerQuery.contains('para') || lowerQuery.contains('pana'))
          _SearchResult(id: 1, name: 'Paracetamol 500mg', subtitle: '20 tablets', isFromCabinet: true),
        if (lowerQuery.contains('ibu') || lowerQuery.contains('adv'))
          _SearchResult(id: 2, name: 'Ibuprofen 400mg', subtitle: '10 tablets', isFromCabinet: true),
      ];
      _referenceResults = [
        if (lowerQuery.contains('para'))
          _SearchResult(id: 101, name: 'Paracetamol', subtitle: 'Analgesic, Antipyretic', isFromCabinet: false),
        if (lowerQuery.contains('ibu'))
          _SearchResult(id: 102, name: 'Ibuprofen', subtitle: 'NSAID', isFromCabinet: false),
        if (lowerQuery.contains('asp'))
          _SearchResult(id: 103, name: 'Aspirin', subtitle: 'NSAID, Antiplatelet', isFromCabinet: false),
      ];
      _isSearching = false;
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
          ..._cabinetResults.map((r) => _buildResultItem(r, isDark, textColor)),
          const SizedBox(height: 24),
        ],
        if (_referenceResults.isNotEmpty) ...[
          Text(copy.searchFromReference, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
          const SizedBox(height: 12),
          ..._referenceResults.map((r) => _buildResultItem(r, isDark, textColor)),
        ],
      ],
    );
  }

  Widget _buildResultItem(_SearchResult item, bool isDark, Color textColor) {
    final color = item.isFromCabinet ? electricCyan : Colors.purple;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {},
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
                decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                child: Icon(item.isFromCabinet ? Icons.medication : Icons.science, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    if (item.subtitle != null) Text(item.subtitle!, style: TextStyle(fontSize: 12, color: color)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
