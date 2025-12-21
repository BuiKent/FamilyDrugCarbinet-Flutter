import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../repositories/drug_reference_service.dart';
import 'drug_matcher.dart';

/// Service for drug name suggestions and autocomplete
class DrugSuggestionService {
  final DrugReferenceService _drugRef;
  final DrugMatcher _matcher = DrugMatcher();
  List<String>? _cachedNames;
  
  DrugSuggestionService({DrugReferenceService? drugRef}) 
      : _drugRef = drugRef ?? DrugReferenceService();

  /// Get all known medicine names (brand + generic)
  Future<List<String>> getAllNames() async {
    if (_cachedNames != null) return _cachedNames!;
    
    try {
      // 1. Get from JSON asset
      final jsonString = await rootBundle.loadString('assets/data/medicine_names.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      final assetNames = jsonList.cast<String>();

      // 2. Get from monographs (active ingredients)
      final monographs = await _drugRef.getAllMonographs();
      final monographNames = monographs.map((m) => m.activeIngredient).toList();

      // 3. Combine and deduplicate
      final allNames = {...assetNames, ...monographNames}.toList();
      allNames.sort();
      
      _cachedNames = allNames;
      return allNames;
    } catch (e) {
      return [];
    }
  }

  /// Get suggestions based on query
  Future<List<String>> getSuggestions(String query) async {
    if (query.length < 2) return [];
    
    final allNames = await getAllNames();
    final lowercaseQuery = query.toLowerCase();
    
    return allNames
        .where((name) => name.toLowerCase().contains(lowercaseQuery))
        .take(10)
        .toList();
  }

  /// Try to find more details for a name
  Future<Map<String, dynamic>> getDetailsForName(String name) async {
    final monograph = await _drugRef.searchMonographs(name);
    if (monograph.isNotEmpty) {
      return {
        'ingredient': monograph.first.activeIngredient,
        'monographId': monograph.first.id,
        'groupHint': monograph.first.tagNameList.firstOrNull,
        'therapeuticClass': monograph.first.therapeuticClass,
      };
    }
    return {};
  }
}
