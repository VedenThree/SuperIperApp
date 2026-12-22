import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fedeltea/data/stores.dart';
import 'package:fedeltea/models/loyalty_card.dart';
import 'package:fedeltea/theme/theme.dart';

/// Inizio del testo nel QR di una carta condivisa, con la versione del
/// formato: se in futuro cambiano i campi, la versione sale.
const sharePrefix = 'FEDELTEA:1:';

/// Il testo da mettere nel QR per condividere [card].
String encodeSharedCard(LoyaltyCard card) {
  final data = <String, Object>{
    'n': card.name,
    'c': card.code,
    'f': card.barcodeFormat,
    'h': card.holder,
    'k': card.category,
    // il colore serve anche se chi riceve non ha il negozio nell'elenco
    'col': card.displayColor.toARGB32(),
    if (card.storeId != null) 's': card.storeId!,
  };
  return sharePrefix + base64Url.encode(utf8.encode(jsonEncode(data)));
}

/// Vero se [value] viene dal QR di una carta condivisa.
bool isSharedCard(String value) => value.startsWith('FEDELTEA:');

/// La carta contenuta nel QR, o null se il testo non è valido o è di una
/// versione più nuova che questa app non sa leggere.
LoyaltyCard? decodeSharedCard(String value) {
  if (!value.startsWith(sharePrefix)) return null;
  try {
    final json = utf8.decode(base64Url.decode(value.substring(sharePrefix.length)));
    final data = jsonDecode(json) as Map<String, dynamic>;

    final code = (data['c'] as String).trim();
    final name = (data['n'] as String? ?? '').trim();
    if (code.isEmpty) return null;

    // Il negozio potrebbe non esistere nell'elenco di chi riceve:
    // in quel caso diventa un "Altro negozio" con nome e colore.
    final store = storeById(data['s'] as String?);
    if (store == null && name.isEmpty) return null;

    final category = data['k'] as String?;
    final color = data['col'] as int?;

    return LoyaltyCard(
      name: store?.name ?? name,
      code: code,
      barcodeFormat: data['f'] as String? ?? 'CODE_128',
      holder: (data['h'] as String? ?? '').trim(),
      category: cardCategories.contains(category)
          ? category!
          : store?.category ?? cardCategories.last,
      storeId: store?.id,
      color: store?.color ?? (color != null ? Color(color) : cardColors.first),
    );
  } catch (_) {
    return null;
  }
}
