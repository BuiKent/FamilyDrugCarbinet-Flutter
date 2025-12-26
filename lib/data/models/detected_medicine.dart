/// Scanning mode for the vision engine
enum VisionMode { medicine, prescription }

/// Detected medicine item from cabinet scan
class DetectedMedicine {
  final String text;
  final String? ingredient;
  final String? strength;
  final String? company;
  final double confidence;
  bool isSelected;
  String? groupId; // Added for Smart Review flow

  DetectedMedicine({
    required this.text,
    this.ingredient,
    this.strength,
    this.company,
    this.confidence = 0.8,
    this.isSelected = true,
    this.groupId,
  });

  DetectedMedicine copyWith({
    String? text,
    String? ingredient,
    String? strength,
    String? company,
    double? confidence,
    bool? isSelected,
    String? groupId,
  }) {
    return DetectedMedicine(
      text: text ?? this.text,
      ingredient: ingredient ?? this.ingredient,
      strength: strength ?? this.strength,
      company: company ?? this.company,
      confidence: confidence ?? this.confidence,
      isSelected: isSelected ?? this.isSelected,
      groupId: groupId ?? this.groupId,
    );
  }
}
