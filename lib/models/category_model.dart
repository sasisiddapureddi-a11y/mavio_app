import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String slug;
  final String name;
  final String emoji;
  final String colorHex;

  const CategoryModel({
    required this.id,
    required this.slug,
    required this.name,
    required this.emoji,
    required this.colorHex,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String? ?? '',
        slug: json['slug'] as String? ?? 'general',
        name: json['name'] as String? ?? 'General',
        emoji: json['emoji'] as String? ?? '📌',
        colorHex: json['color_hex'] as String? ?? '#FF6B00',
      );

  Color get color {
    try {
      final hex = colorHex.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFFFF6B00);
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'emoji': emoji,
        'color_hex': colorHex,
      };
}
