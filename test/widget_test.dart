import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:superiper_app/features/cards/data/card_repository.dart';
import 'package:superiper_app/main.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'package:superiper_app/providers/card_provider.dart';
import 'package:superiper_app/router/router.dart';

/// Repository in memoria: nei test il database sqflite non è disponibile.
class MemoryCardRepository extends CardRepository {
  final List<LoyaltyCard> saved = [];

  @override
  Future<List<LoyaltyCard>> getAll() async => List.of(saved);

  @override
  Future<void> insert(LoyaltyCard card) async {
    if (saved.any((c) => c.code == card.code)) {
      throw Exception('Carta già presente');
    }
    saved.add(card);
  }

  @override
  Future<void> update(String originalCode, LoyaltyCard card) async {
    final i = saved.indexWhere((c) => c.code == originalCode);
    if (i != -1) saved[i] = card;
  }

  @override
  Future<void> delete(String code) async =>
      saved.removeWhere((c) => c.code == code);
}

const _esselunga = LoyaltyCard(
  name: 'Esselunga',
  code: '9820 4512 7308 64',
  holder: 'Mario Rossi',
  category: 'Spesa',
);

void main() {
  // nei test non c'è rete: i font restano quelli di default
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Aggiunge una carta dal primo avvio', (WidgetTester tester) async {
    AppRoutes.cardProvider = CardProvider(repository: MemoryCardRepository());

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Portafoglio vuoto
    expect(find.text('Il portafoglio è pronto'), findsOneWidget);

    // Apre il popup e compila i dati
    await tester.ensureVisible(find.text('Inserisci a mano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inserisci a mano'));
    await tester.pumpAndSettle();
    expect(find.text('Nuova carta'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Es. Natura Bio'), 'Natura Bio');
    await tester.enterText(find.widgetWithText(TextField, '9820 4512 7308 64'), '98204512730864');
    await tester.pump();

    await tester.ensureVisible(find.text('Salva carta'));
    await tester.tap(find.text('Salva carta'));
    await tester.pumpAndSettle();

    // La carta compare nella Home
    expect(find.text('Il portafoglio è pronto'), findsNothing);
    expect(find.text('Natura Bio'), findsOneWidget);
    expect(find.text('1 carta fedeltà, sempre con te'), findsOneWidget);
  });

  test('updateCard changes the saved card data', () async {
    final repository = MemoryCardRepository();
    final provider = CardProvider(repository: repository);
    await provider.addCard(_esselunga);

    await provider.updateCard(
      _esselunga.code,
      name: 'Lidl',
      code: '9999 8888 7777 66',
      category: 'Supermercato',
      holder: 'Luigi Verdi',
    );

    final updated = provider.cards.firstWhere((card) => card.name == 'Lidl');
    expect(updated.code, '9999 8888 7777 66');
    expect(updated.category, 'Supermercato');
    expect(updated.holder, 'Luigi Verdi');
    expect(repository.saved.single.name, 'Lidl');
  });

  test('deleteCard removes the card from the list', () async {
    final provider = CardProvider(repository: MemoryCardRepository());
    await provider.addCard(_esselunga);

    await provider.deleteCard(_esselunga.code);

    expect(provider.cards, isEmpty);
  });

  test('addCard refuses a duplicate card', () async {
    final provider = CardProvider(repository: MemoryCardRepository());

    expect(await provider.addCard(_esselunga), isTrue);
    expect(await provider.addCard(_esselunga), isFalse);
    expect(provider.cards.length, 1);
  });
}
