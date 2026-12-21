import 'package:flutter/material.dart';
import 'package:superiper_app/data/stores.dart';

// valore segnaposto per distinguere "non cambiare" da "togli il negozio"
const Object _keep = Object();

class LoyaltyCard {
  final String name;
  final String code;
  final String category;
  final String holder;
  final String type;
  final String barcodeFormat;

  /// Numero stampato sulla carta, se è diverso dal contenuto del codice a
  /// barre (es. Q8). Vuoto se coincide.
  final String printedNumber;

  /// Negozio dell'elenco; null per "Altro negozio".
  final String? storeId;

  /// Colore scelto a mano, usato solo per "Altro negozio".
  final Color color;
  final DateTime? addedAt;
  final bool isFavorite;

  const LoyaltyCard({
    required this.name,
    required this.code,
    this.category = '',
    this.holder = '',
    this.type = 'Carta fedeltà',
    this.barcodeFormat = 'CODE_128',
    this.printedNumber = '',
    this.storeId,
    this.color = const Color(0xFF0B7A65),
    this.addedAt,
    this.isFavorite = false,
  });

  Store? get store => storeById(storeId);

  /// Colore con cui disegnare la carta: quello del negozio, se c'è.
  Color get displayColor => store?.color ?? color;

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
    String? barcodeFormat,
    String? printedNumber,
    Object? storeId = _keep,
    Color? color,
    bool? isFavorite,
  }) {
    return LoyaltyCard(
      name: name ?? this.name,
      code: code ?? this.code,
      category: category ?? this.category,
      holder: holder ?? this.holder,
      type: type ?? this.type,
      barcodeFormat: barcodeFormat ?? this.barcodeFormat,
      printedNumber: printedNumber ?? this.printedNumber,
      storeId: identical(storeId, _keep) ? this.storeId : storeId as String?,
      color: color ?? this.color,
      addedAt: addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
