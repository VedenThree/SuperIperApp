import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

/// I formati con le guard bar: le barre di inizio, centro e fine più lunghe
/// delle altre, come sono stampate sulle carte EAN/UPC.
const _guardBarcodes = {'EAN 13', 'EAN 8', 'UPC A', 'UPC E'};

/// Il codice a barre della carta. Per EAN e UPC allunga le guard bar,
/// gli altri formati (Code 128, QR...) li disegna così come sono.
class CardBarcode extends StatelessWidget {
  const CardBarcode({super.key, required this.barcode, required this.data});

  final Barcode barcode;
  final String data;

  @override
  Widget build(BuildContext context) {
    if (!_guardBarcodes.contains(barcode.name)) {
      return BarcodeWidget(
        barcode: barcode,
        data: data,
        drawText: false,
        color: Colors.black,
        backgroundColor: Colors.white,
      );
    }

    return Semantics(
      label: data,
      child: CustomPaint(
        size: Size.infinite,
        painter: _GuardBarPainter(barcode, data),
      ),
    );
  }
}

class _GuardBarPainter extends CustomPainter {
  _GuardBarPainter(this.barcode, this.data);

  final Barcode barcode;
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final paint = Paint()..color = Colors.black;
    for (final bar in barcodeBars(barcode, data, size)) {
      canvas.drawRect(bar, paint);
    }
  }

  @override
  bool shouldRepaint(_GuardBarPainter old) =>
      old.barcode.name != barcode.name || old.data != data;
}

/// Le barre nere da disegnare in [size]: le guard bar alte quanto tutto lo
/// spazio, le altre più corte di 5 moduli, come nello standard EAN.
List<Rect> barcodeBars(Barcode barcode, String data, Size size) {
  final bars = barcode
      .make(data, width: size.width, height: size.height, drawText: false)
      .whereType<BarcodeBar>()
      .where((bar) => bar.black)
      .toList();
  if (bars.isEmpty) return const [];

  // la prima barra (della guardia di inizio) è larga esattamente un modulo
  final module = bars.first.width;
  final guards = _guardBarcodes.contains(barcode.name)
      ? _guardModules((size.width / module).round())
      : const <int>{};
  if (guards.isEmpty) {
    return [for (final bar in bars) Rect.fromLTWH(bar.left, 0, bar.width, size.height)];
  }
  final shortHeight = size.height - module * 5;

  return [
    for (final bar in bars)
      Rect.fromLTWH(
        bar.left,
        0,
        bar.width,
        guards.contains((bar.left / module).round()) ? size.height : shortHeight,
      ),
  ];
}

/// I moduli in cui iniziano le guard bar, secondo la lunghezza del simbolo.
Set<int> _guardModules(int modules) => switch (modules) {
      95 => const {0, 2, 46, 48, 92, 94}, // EAN-13 e UPC-A
      67 => const {0, 2, 32, 34, 64, 66}, // EAN-8
      51 => const {0, 2, 46, 48, 50}, // UPC-E
      _ => const {},
    };
