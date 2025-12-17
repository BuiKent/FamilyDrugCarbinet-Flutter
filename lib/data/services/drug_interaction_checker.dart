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

  DrugInteractionChecker(this._interactions);

  /// Check interactions between a list of ingredients
  /// Returns list of interactions sorted by severity (HIGH first)
  List<DrugInteractionResult> checkInteractions(List<String> ingredients) {
    if (ingredients.length < 2) return [];

    final found = <DrugInteractionResult>[];

    // Check each pair of ingredients
    for (var i = 0; i < ingredients.length; i++) {
      for (var j = i + 1; j < ingredients.length; j++) {
        final interaction = _findInteraction(
          ingredients[i].trim().toLowerCase(),
          ingredients[j].trim().toLowerCase(),
        );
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
      return severityOrder[a.severity]!.compareTo(severityOrder[b.severity]!);
    });

    return found;
  }

  /// Check if any interaction has HIGH severity
  bool hasHighSeverityInteraction(List<DrugInteractionResult> interactions) {
    return interactions.any((i) => i.severity == InteractionSeverity.high);
  }

  /// Find interaction between two ingredients in database
  DrugInteractionResult? _findInteraction(String drugA, String drugB) {
    for (final interaction in _interactions) {
      final interactionDrugA = interaction.drugA.toLowerCase();
      final interactionDrugB = interaction.drugB.toLowerCase();

      final match = (interactionDrugA.contains(drugA) && interactionDrugB.contains(drugB)) ||
          (interactionDrugA.contains(drugB) && interactionDrugB.contains(drugA));

      if (match) {
        return DrugInteractionResult(
          drugA: drugA,
          drugB: drugB,
          severity: _parseSeverityEnum(interaction.severity),
          description: interaction.description,
          recommendation: interaction.recommendation,
        );
      }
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
