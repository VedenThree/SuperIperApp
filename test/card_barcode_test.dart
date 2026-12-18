import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:superiper_app/widgets/homepage/card_barcode.dart';

void main() {
  const size = Size(268, 76);

  int tallBars(Barcode barcode, String data) =>
      barcodeBars(barcode, data, size).where((bar) => bar.height == size.height).length;

  test('EAN-13 e UPC-A hanno 6 guard bar più lunghe', () {
    expect(tallBars(Barcode.ean13(), '8001234567897'), 6);
    expect(tallBars(Barcode.upcA(), '036000291452'), 6);
  });

  test('EAN-8 ha 6 guard bar, UPC-E 5', () {
    expect(tallBars(Barcode.ean8(), '96385074'), 6);
    expect(tallBars(Barcode.upcE(), '01234565'), 5);
  });

  test('Le altre barre di un EAN sono più corte delle guard bar', () {
    final bars = barcodeBars(Barcode.ean13(), '8001234567897', size);
    expect(bars.where((bar) => bar.height < size.height), isNotEmpty);
  });

  test('Il Code 128 non ha guard bar: tutte le barre sono uguali', () {
    final bars = barcodeBars(Barcode.code128(), '1234567890123', size);
    final heights = bars.map((bar) => bar.height).toSet();
    expect(heights, hasLength(1));
  });
}
