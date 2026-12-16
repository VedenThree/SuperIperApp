import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:superiper_app/main.dart';
import 'package:superiper_app/providers/card_provider.dart';

void main() {
  // nei test non c'è rete: i font restano quelli di default
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Aggiunge una carta dal pulsante +', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // All'avvio c'è la carta di esempio
    expect(find.text('Esselunga'), findsOneWidget);
    expect(find.text('1 carta fedeltà, sempre con te'), findsOneWidget);

    // Apre il popup e compila i dati
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Nuova carta'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Es. Natura Bio'), 'Natura Bio');
    await tester.enterText(find.widgetWithText(TextField, '9820 4512 7308 64'), '98204512730864');
    await tester.pump();

    await tester.ensureVisible(find.text('Salva carta'));
    await tester.tap(find.text('Salva carta'));
    await tester.pumpAndSettle();

    // La carta compare nella Home
    expect(find.text('Natura Bio'), findsOneWidget);
    expect(find.text('2 carte fedeltà, sempre con te'), findsOneWidget);
  });

  test('updateCard changes the saved card data', () {
    final provider = CardProvider();
    final original = provider.cards.first;

    provider.updateCard(
      original.code,
      name: 'Lidl',
      code: '9999 8888 7777 66',
      category: 'Supermercato',
      holder: 'Luigi Verdi',
    );

    final updated = provider.cards.firstWhere((card) => card.name == 'Lidl');
    expect(updated.code, '9999 8888 7777 66');
    expect(updated.category, 'Supermercato');
    expect(updated.holder, 'Luigi Verdi');
  });

  test('deleteCard removes the card from the list', () {
    final provider = CardProvider();
    final original = provider.cards.first;

    provider.deleteCard(original.code);

    expect(provider.cards.any((card) => card.code == original.code), isFalse);
  });
}
