class Outfit {
  final String id;
  final String name;
  final List<String> clothingItemIds;
  final String? notes;
  final String? occasion;
  final DateTime createdAt;

  Outfit({
    required this.id,
    required this.name,
    required this.clothingItemIds,
    this.notes,
    this.occasion,
    required this.createdAt,
  });

  Outfit copyWith({
    String? id,
    String? name,
    List<String>? clothingItemIds,
    String? notes,
    String? occasion,
    DateTime? createdAt,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      clothingItemIds: clothingItemIds ?? this.clothingItemIds,
      notes: notes ?? this.notes,
      occasion: occasion ?? this.occasion,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'clothingItemIds': clothingItemIds.join(','),
      'notes': notes,
      'occasion': occasion,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Outfit.fromMap(Map<String, dynamic> map) {
    final idsStr = map['clothingItemIds'] as String;
    return Outfit(
      id: map['id'] as String,
      name: map['name'] as String,
      clothingItemIds: idsStr.isEmpty ? [] : idsStr.split(','),
      notes: map['notes'] as String?,
      occasion: map['occasion'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
