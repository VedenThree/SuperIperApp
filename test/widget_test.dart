import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:superiper_app/data/card_repository.dart';
import 'package:superiper_app/data/stores.dart';
import 'package:superiper_app/main.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'package:superiper_app/providers/card_provider.dart';
import 'package:superiper_app/router/router.dart';
import 'package:superiper_app/theme/theme.dart';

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

    // Senza negozio non si può salvare: si sceglie "Altro negozio"
    await tester.tap(find.text('Scegli il negozio'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Altro negozio'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Altro negozio'));
    await tester.pumpAndSettle();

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
      _esselunga.copyWith(
        name: 'Lidl',
        code: '9999 8888 7777 66',
        category: 'Supermercato',
        holder: 'Luigi Verdi',
        storeId: 'lidl',
      ),
    );

    final updated = provider.cards.firstWhere((card) => card.name == 'Lidl');
    expect(updated.code, '9999 8888 7777 66');
    expect(updated.category, 'Supermercato');
    expect(updated.holder, 'Luigi Verdi');
    expect(updated.store?.id, 'lidl');
    expect(repository.saved.single.name, 'Lidl');
  });

  testWidgets('Scegliendo un negozio della lista la carta ne prende nome e colore', (tester) async {
    final repository = MemoryCardRepository();
    AppRoutes.cardProvider = CardProvider(repository: repository);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Inserisci a mano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inserisci a mano'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scegli il negozio'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Cerca un negozio'), 'coop');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coop'));
    await tester.pumpAndSettle();

    // per i negozi dell'elenco non si sceglie né il nome né il colore
    expect(find.widgetWithText(TextField, 'Es. Natura Bio'), findsNothing);
    expect(find.text('Colore'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, '9820 4512 7308 64'), '12345678');
    await tester.pump();
    await tester.ensureVisible(find.text('Salva carta'));
    await tester.tap(find.text('Salva carta'));
    await tester.pumpAndSettle();

    final saved = repository.saved.single;
    expect(saved.name, 'Coop');
    expect(saved.storeId, 'coop');
    expect(saved.displayColor, storeById('coop')!.color);
  });

  test('matchStoreByName riconosce i negozi dal nome scritto a mano', () {
    expect(matchStoreByName('COOP')?.id, 'coop');
    expect(matchStoreByName('Coop Lombardia')?.id, 'coop');
    expect(matchStoreByName('mercato')?.id, 'mercato');
    expect(matchStoreByName('Acqua e Sapone')?.id, 'acqua_sapone');
    expect(matchStoreByName('Acqua & Sapone')?.id, 'acqua_sapone');
    expect(matchStoreByName('leroy merlin')?.id, 'leroy_merlin');
    expect(matchStoreByName('Iperal'), isNull);
    expect(matchStoreByName('Natura Bio'), isNull);
    expect(matchStoreByName('Basko')?.id, 'basko');
    expect(matchStoreByName('Eni Live')?.id, 'eni');
  });

  test('Ogni negozio ha un id unico e una categoria valida', () {
    expect(stores.map((s) => s.id).toSet().length, stores.length);
    for (final s in stores) {
      expect(cardCategories, contains(s.category), reason: s.id);
    }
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
