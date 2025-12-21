import '../models/models.dart';

// Use InteractionSeverity from enums.dart

/// Drug interaction check result
class DrugInteractionResult {
  final String drugA;
  final String drugB;
  final InteractionSeverity severity;
  final String description;
  final String recommendation;

  const DrugInteractionResult({
    required this.drugA,
    required this.drugB,
    required this.severity,
    required this.description,
    this.recommendation = '',
  });
}

/// Checks drug interactions between multiple ingredients
class DrugInteractionChecker {
  final List<DrugInteraction> _interactions;
  late final Map<String, DrugInteraction> _interactionMap;

  DrugInteractionChecker(this._interactions) {
    _interactionMap = _buildInteractionMap();
  }

  /// Build an optimized lookup map: "drug1|drug2" -> interaction
  Map<String, DrugInteraction> _buildInteractionMap() {
    final map = <String, DrugInteraction>{};
    for (final interaction in _interactions) {
      final a = interaction.drugA.toLowerCase().trim();
      final b = interaction.drugB.toLowerCase().trim();
      // Store with sorted keys to handle symmetry
      final key = a.hashCode < b.hashCode ? '$a|$b' : '$b|$a';
      map[key] = interaction;
    }
    return map;
  }

  /// Check interactions between a list of ingredients
  /// Returns list of interactions sorted by severity (HIGH first)
  List<DrugInteractionResult> checkInteractions(List<String> ingredients) {
    if (ingredients.length < 2) return [];

    // Remove duplicates and normalize
    final uniqueIngredients = ingredients
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    if (uniqueIngredients.length < 2) return [];

    final found = <DrugInteractionResult>[];

    // Check each pair of ingredients (O(N^2) lookups)
    for (var i = 0; i < uniqueIngredients.length; i++) {
      for (var j = i + 1; j < uniqueIngredients.length; j++) {
        final drugA = uniqueIngredients[i];
        final drugB = uniqueIngredients[j];
        
        final interaction = _findInteraction(drugA, drugB);
        if (interaction != null) {
          found.add(interaction);
        }
      }
    }

    // Sort by severity (HIGH first)
    found.sort((a, b) {
      final severityOrder = {
        InteractionSeverity.high: 0,
        InteractionSeverity.moderate: 1,
        InteractionSeverity.low: 2,
      };
      return (severityOrder[a.severity] ?? 3).compareTo(severityOrder[b.severity] ?? 3);
    });

    return found;
  }

  /// Check if any interaction has HIGH severity
  bool hasHighSeverityInteraction(List<DrugInteractionResult> interactions) {
    return interactions.any((i) => i.severity == InteractionSeverity.high);
  }

  /// Find interaction between two ingredients using the pre-indexed Map
  DrugInteractionResult? _findInteraction(String drugA, String drugB) {
    final key = drugA.hashCode < drugB.hashCode ? '$drugA|$drugB' : '$drugB|$drugA';
    final interaction = _interactionMap[key];

    if (interaction != null) {
      return DrugInteractionResult(
        drugA: drugA,
        drugB: drugB,
        severity: _parseSeverityEnum(interaction.severity),
        description: interaction.description,
        recommendation: interaction.recommendation,
      );
    }
    return null;
  }

  InteractionSeverity _parseSeverityEnum(dynamic severity) {
    if (severity is InteractionSeverity) {
      return severity;
    }
    switch (severity.toString().toUpperCase()) {
      case 'HIGH':
        return InteractionSeverity.high;
      case 'MODERATE':
        return InteractionSeverity.moderate;
      case 'LOW':
      default:
        return InteractionSeverity.low;
    }
  }
}
