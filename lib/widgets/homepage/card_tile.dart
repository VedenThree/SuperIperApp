import 'package:flutter/material.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'package:superiper_app/widgets/homepage/store_logo.dart';

/// Carta nella Home: si vede solo il logo del negozio sul suo colore.
class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.card,
    required this.onTap,
    required this.onLongPress,
    this.favorite = false,
  });

  final LoyaltyCard card;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool favorite; // versione grande della fila "Preferiti"

  @override
  Widget build(BuildContext context) {
    final color = card.displayColor;
    final radius = BorderRadius.circular(favorite ? 20 : 18);

    return Semantics(
      label: card.name,
      button: true,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          // le carte chiare hanno un bordo, per staccarsi dallo sfondo della pagina
          side: isLightCard(color)
              ? BorderSide(color: Theme.of(context).colorScheme.outline)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: favorite ? 22 : 18, vertical: favorite ? 20 : 16),
            child: Center(
              child: StoreLogo(
                store: card.store,
                name: card.name,
                background: color,
                textSize: favorite ? 20 : 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
