/// Medicine category/group (Pain relief, Blood pressure, Digestive...)
class MedicineGroup {
  final String id; // "pain_fever"
  final String label; // "Hạ sốt – Giảm đau"
  final String iconKey; // "pill", "heart", "stomach"...
  final String colorKey; // Map to extra colors

  const MedicineGroup({
    required this.id,
    required this.label,
    required this.iconKey,
    required this.colorKey,
  });

  MedicineGroup copyWith({
    String? id,
    String? label,
    String? iconKey,
    String? colorKey,
  }) {
    return MedicineGroup(
      id: id ?? this.id,
      label: label ?? this.label,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'iconKey': iconKey,
      'colorKey': colorKey,
    };
  }

  factory MedicineGroup.fromMap(Map<String, dynamic> map) {
    return MedicineGroup(
      id: map['id'] as String,
      label: map['label'] as String,
      iconKey: map['iconKey'] as String? ?? 'pill',
      colorKey: map['colorKey'] as String? ?? 'blue',
    );
  }

  factory MedicineGroup.fromJson(Map<String, dynamic> json) {
    return MedicineGroup(
      id: json['id'] as String,
      label: json['label'] as String,
      iconKey: json['iconKey'] as String? ?? 'pill',
      colorKey: json['colorKey'] as String? ?? 'blue',
    );
  }
}
