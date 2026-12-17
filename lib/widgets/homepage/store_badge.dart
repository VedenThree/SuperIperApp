import 'package:flutter/material.dart';
import 'package:superiper_app/data/stores.dart';
import 'package:superiper_app/widgets/homepage/monogram.dart';

/// Logo del negozio su un riquadro bianco; se il negozio non ha logo
/// (o è un "Altro negozio") mostra l'iniziale del nome.
class StoreBadge extends StatelessWidget {
  const StoreBadge({super.key, required this.store, required this.name, this.size = 30});

  final Store? store;

  /// Nome usato per l'iniziale quando manca il logo.
  final String name;

  /// Altezza del badge; il logo è largo il doppio, perché molti loghi sono orizzontali.
  final double size;

  @override
  Widget build(BuildContext context) {
    final logo = store?.logo;
    final letter = name.isEmpty ? '?' : name[0].toUpperCase();
    if (logo == null) return Monogram(letter: letter, size: size);

    return Container(
      width: size * 2,
      height: size,
      padding: EdgeInsets.symmetric(horizontal: size * 0.14, vertical: size * 0.1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size / 3.5),
      ),
      child: Image.asset(
        logo,
        fit: BoxFit.contain,
        semanticLabel: store!.name,
        // se l'immagine non si carica, si torna all'iniziale
        errorBuilder: (_, _, _) => Center(
          child: Text(
            letter,
            style: TextStyle(fontSize: size / 2, fontWeight: FontWeight.w700, color: store!.color),
          ),
        ),
      ),
    );
  }
}
