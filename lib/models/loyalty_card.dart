import 'package:flutter/material.dart';

class LoyaltyCard {
  final String name;
  final String code;
  final String category;
  final Color color;
  final String holder;
  final DateTime addedAt;
  final bool isFavorite;

  const LoyaltyCard({
    required this.name,
    required this.code,
    required this.category,
    required this.color,
    required this.holder,
    required this.addedAt,
    this.isFavorite = false,
  });

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  String get last4 {
    final c = code.replaceAll(' ', '');
    return c.length <= 4 ? c : c.substring(c.length - 4);
  }

  LoyaltyCard copyWith({
    String? name,
    String? code,
    String? category,
    Color? color,
    String? holder,
    bool? isFavorite,
  }) {
    return LoyaltyCard(
      name: name ?? this.name,
      code: code ?? this.code,
      category: category ?? this.category,
      color: color ?? this.color,
      holder: holder ?? this.holder,
      addedAt: addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
