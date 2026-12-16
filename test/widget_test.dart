import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:superiper_app/main.dart';

void main() {
  // nei test non c'è rete: i font restano quelli di default
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Aggiunge una carta dal primo avvio', (WidgetTester tester) async {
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

    await tester.enterText(find.byType(TextField).at(0), 'Natura Bio');
    await tester.enterText(find.byType(TextField).at(1), '98204512730864');
    await tester.pump();

    await tester.ensureVisible(find.text('Salva carta'));
    await tester.tap(find.text('Salva carta'));
    await tester.pumpAndSettle();

    // La carta compare nella Home
    expect(find.text('Il portafoglio è pronto'), findsNothing);
    expect(find.text('Natura Bio'), findsOneWidget);
    expect(find.text('1 carta fedeltà, sempre con te'), findsOneWidget);
  });
}
