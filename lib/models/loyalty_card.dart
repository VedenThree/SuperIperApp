import 'package:flutter/material.dart';

class LoyaltyCard {
  final String name;
  final String code;
  final String category;
  final String holder;
  final String type;
  final Color color;
  final DateTime? addedAt; // null per le carte di esempio
  final bool isFavorite;

  const LoyaltyCard({
    required this.name,
    required this.code,
    this.category = '',
    this.holder = '',
    this.type = 'Carta fedeltà',
    this.color = const Color(0xFF0B7A65),
    this.addedAt,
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
    String? holder,
    String? type,
    Color? color,
    bool? isFavorite,
  }) {
    return LoyaltyCard(
      name: name ?? this.name,
      code: code ?? this.code,
      category: category ?? this.category,
      holder: holder ?? this.holder,
      type: type ?? this.type,
      color: color ?? this.color,
      addedAt: addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
