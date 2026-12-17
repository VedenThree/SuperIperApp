import 'package:flutter/material.dart';
import 'package:superiper_app/data/stores.dart';
import 'package:superiper_app/theme/theme.dart';

/// Vero se la carta è chiara: sopra servono testo e icone scuri.
bool isLightCard(Color background) => background.computeLuminance() > 0.45;

/// Colore di testo e icone sopra una carta di colore [background].
Color onCardColor(Color background) =>
    isLightCard(background) ? const Color(0xFF14202E) : Colors.white;

/// Il logo del negozio, senza riquadro: si appoggia direttamente sul colore
/// della carta. Per i negozi senza logo (e per "Altro negozio") mostra il nome.
class StoreLogo extends StatelessWidget {
  const StoreLogo({
    super.key,
    required this.store,
    required this.name,
    required this.background,
    this.textSize = 18,
  });

  final Store? store;
  final String name;

  /// Colore della carta, per scegliere il colore del nome.
  final Color background;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    final nameText = Text(
      name.isEmpty ? 'Nome negozio' : name,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: titleFont(size: textSize, color: onCardColor(background)),
    );
    final logo = store?.logo;
    if (logo == null) return Center(child: nameText);

    return Image.asset(
      logo,
      fit: BoxFit.contain,
      semanticLabel: store!.name,
      // se l'immagine non si carica, si mostra il nome
      errorBuilder: (_, _, _) => Center(child: nameText),
    );
  }
}
