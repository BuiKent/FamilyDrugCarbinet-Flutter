/// Cabinet entity - Storage location for medicines
class Cabinet {
  final int id;
  final String name;
  final String? description;
  final bool isDefault;
  final int sortOrder;

  const Cabinet({
    this.id = 0,
    required this.name,
    this.description,
    this.isDefault = false,
    this.sortOrder = 0,
  });

  Cabinet copyWith({
    int? id,
    String? name,
    String? description,
    bool? isDefault,
    int? sortOrder,
  }) {
    return Cabinet(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'isDefault': isDefault ? 1 : 0,
      'sortOrder': sortOrder,
    };
  }

  factory Cabinet.fromMap(Map<String, dynamic> map) {
    return Cabinet(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
      isDefault: (map['isDefault'] as int?) == 1,
      sortOrder: map['sortOrder'] as int? ?? 0,
    );
  }
}
