import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fedeltea/models/loyalty_card.dart';
import 'package:fedeltea/utils/card_share.dart';

void main() {
  test('una carta di un altro negozio torna uguale dopo la condivisione', () {
    const card = LoyaltyCard(
      name: 'Natura Bio',
      code: '0012345678',
      barcodeFormat: 'ean13',
      holder: 'Giulia Rossi',
      category: 'Spesa',
      color: Color(0xFF123456),
    );

    final text = encodeSharedCard(card);
    expect(text, startsWith(sharePrefix));
    expect(isSharedCard(text), isTrue);

    final shared = decodeSharedCard(text)!;
    expect(shared.name, 'Natura Bio');
    expect(shared.code, '0012345678');
    expect(shared.barcodeFormat, 'ean13');
    expect(shared.holder, 'Giulia Rossi');
    expect(shared.category, 'Spesa');
    expect(shared.storeId, isNull);
    expect(shared.color, const Color(0xFF123456));
  });

  test('accenti e caratteri speciali restano intatti', () {
    const card = LoyaltyCard(name: 'Caffè & Più', code: '42', holder: 'Niccolò');
    final shared = decodeSharedCard(encodeSharedCard(card))!;

    expect(shared.name, 'Caffè & Più');
    expect(shared.holder, 'Niccolò');
  });

  test('un negozio sconosciuto diventa un "Altro negozio"', () {
    const card = LoyaltyCard(name: 'Negozio Futuro', code: '99', storeId: 'non-esiste');
    final shared = decodeSharedCard(encodeSharedCard(card))!;

    expect(shared.storeId, isNull);
    expect(shared.name, 'Negozio Futuro');
  });

  test('testi non validi o di versioni future vengono rifiutati', () {
    expect(decodeSharedCard('1234567890'), isNull);
    expect(decodeSharedCard('${sharePrefix}non-base64!!'), isNull);
    expect(decodeSharedCard('FEDELTEA:2:abc'), isNull);
    expect(isSharedCard('FEDELTEA:2:abc'), isTrue);
    expect(isSharedCard('8001234567890'), isFalse);
  });
}
