import 'enums.dart';

/// Drug interaction database - verified from pharmaceutical sources
class DrugInteraction {
  final int id;
  final String drugA; // Active ingredient A (e.g., "Ibuprofen")
  final String drugB; // Active ingredient B (e.g., "Aspirin")
  final InteractionSeverity severity;
  final String description;
  final String recommendation;
  final String source; // "DrugBank/FDA"

  const DrugInteraction({
    this.id = 0,
    required this.drugA,
    required this.drugB,
    required this.severity,
    required this.description,
    required this.recommendation,
    this.source = 'DrugBank/FDA',
  });

  DrugInteraction copyWith({
    int? id,
    String? drugA,
    String? drugB,
    InteractionSeverity? severity,
    String? description,
    String? recommendation,
    String? source,
  }) {
    return DrugInteraction(
      id: id ?? this.id,
      drugA: drugA ?? this.drugA,
      drugB: drugB ?? this.drugB,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      recommendation: recommendation ?? this.recommendation,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'drugA': drugA,
      'drugB': drugB,
      'severity': severity.name,
      'description': description,
      'recommendation': recommendation,
      'source': source,
    };
  }

  factory DrugInteraction.fromMap(Map<String, dynamic> map) {
    return DrugInteraction(
      id: map['id'] as int? ?? 0,
      drugA: map['drugA'] as String,
      drugB: map['drugB'] as String,
      severity: InteractionSeverityExtension.fromString(map['severity'] as String),
      description: map['description'] as String,
      recommendation: map['recommendation'] as String,
      source: map['source'] as String? ?? 'DrugBank/FDA',
    );
  }

  factory DrugInteraction.fromJson(Map<String, dynamic> json) {
    return DrugInteraction(
      id: json['id'] as int? ?? 0,
      drugA: json['drugA'] as String? ?? json['drug_a'] as String,
      drugB: json['drugB'] as String? ?? json['drug_b'] as String,
      severity: InteractionSeverityExtension.fromString(
        json['severity'] as String? ?? 'LOW',
      ),
      description: json['description'] as String? ?? '',
      recommendation: json['recommendation'] as String? ?? '',
      source: json['source'] as String? ?? 'DrugBank/FDA',
    );
  }
}
