import 'package:flutter/material.dart';

enum ClothingCategory {
  tops,
  bottoms,
  dresses,
  outerwear,
  shoes,
  accessories,
  underwear,
  sportswear,
  other,
}

extension ClothingCategoryExtension on ClothingCategory {
  String get displayName {
    switch (this) {
      case ClothingCategory.tops:
        return 'Tops';
      case ClothingCategory.bottoms:
        return 'Pantalones';
      case ClothingCategory.dresses:
        return 'Vestidos';
      case ClothingCategory.outerwear:
        return 'Abrigos';
      case ClothingCategory.shoes:
        return 'Zapatos';
      case ClothingCategory.accessories:
        return 'Accesorios';
      case ClothingCategory.underwear:
        return 'Ropa interior';
      case ClothingCategory.sportswear:
        return 'Ropa deportiva';
      case ClothingCategory.other:
        return 'Otros';
    }
  }

  String get emoji {
    switch (this) {
      case ClothingCategory.tops:
        return '👕';
      case ClothingCategory.bottoms:
        return '👖';
      case ClothingCategory.dresses:
        return '👗';
      case ClothingCategory.outerwear:
        return '🧥';
      case ClothingCategory.shoes:
        return '👟';
      case ClothingCategory.accessories:
        return '👜';
      case ClothingCategory.underwear:
        return '🩱';
      case ClothingCategory.sportswear:
        return '🏋️';
      case ClothingCategory.other:
        return '🎽';
    }
  }

  Color get color {
    switch (this) {
      case ClothingCategory.tops:
        return const Color(0xFFFF6B6B);
      case ClothingCategory.bottoms:
        return const Color(0xFF4ECDC4);
      case ClothingCategory.dresses:
        return const Color(0xFFFD79A8);
      case ClothingCategory.outerwear:
        return const Color(0xFF6C5CE7);
      case ClothingCategory.shoes:
        return const Color(0xFFE17055);
      case ClothingCategory.accessories:
        return const Color(0xFFFFE66D);
      case ClothingCategory.underwear:
        return const Color(0xFF95E1D3);
      case ClothingCategory.sportswear:
        return const Color(0xFF00B894);
      case ClothingCategory.other:
        return const Color(0xFFA29BFE);
    }
  }
}

class ClothingItem {
  final String id;
  final String name;
  final ClothingCategory category;
  final String color;
  final String? size;
  final String? brand;
  final String? imagePath;
  final String? notes;
  final DateTime createdAt;

  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.size,
    this.brand,
    this.imagePath,
    this.notes,
    required this.createdAt,
  });

  ClothingItem copyWith({
    String? id,
    String? name,
    ClothingCategory? category,
    String? color,
    String? size,
    String? brand,
    String? imagePath,
    String? notes,
    DateTime? createdAt,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      size: size ?? this.size,
      brand: brand ?? this.brand,
      imagePath: imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.index,
      'color': color,
      'size': size,
      'brand': brand,
      'imagePath': imagePath,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ClothingItem.fromMap(Map<String, dynamic> map) {
    return ClothingItem(
      id: map['id'] as String,
      name: map['name'] as String,
      category: ClothingCategory.values[map['category'] as int],
      color: map['color'] as String,
      size: map['size'] as String?,
      brand: map['brand'] as String?,
      imagePath: map['imagePath'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
