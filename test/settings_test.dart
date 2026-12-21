import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:superiper_app/pages/settings.dart';
import 'package:superiper_app/widgets/settings/utils/keep_screen_on.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  PackageInfo.setMockInitialValues(
    appName: 'FedelTea',
    packageName: 'com.example.superiper_app',
    version: '1.2.3',
    buildNumber: '4',
    buildSignature: '',
  );

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Settings()));
    await tester.pumpAndSettle();
  }

  testWidgets('La versione mostrata è quella dell\'app', (tester) async {
    await pumpSettings(tester);
    expect(find.text('v1.2.3'), findsOneWidget);
  });

  testWidgets('L\'interruttore cambia "Schermo sempre acceso"', (tester) async {
    keepScreenOn.value = true;
    await pumpSettings(tester);

    final tile = find.ancestor(of: find.text('Schermo sempre acceso'), matching: find.byType(Row));
    await tester.tap(find.descendant(of: tile.first, matching: find.byType(Switch)));
    await tester.pump();

    expect(keepScreenOn.value, isFalse);
  });

  testWidgets('Apre l\'informativa sulla privacy', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.text('Informativa sulla privacy'));
    await tester.pumpAndSettle();

    expect(find.text('Dove sono le tue carte'), findsOneWidget);
  });

  testWidgets('Apre le licenze open source', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.text('Licenze open source'));
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
  });
}
