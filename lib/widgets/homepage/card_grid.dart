import 'package:flutter/material.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'card_tile.dart';

class CardGrid extends StatelessWidget {
  final List<LoyaltyCard> cards;
  final ValueChanged<LoyaltyCard> onTap;
  final ValueChanged<LoyaltyCard> onLongPress;

  const CardGrid({
    super.key,
    required this.cards,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (cards.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'Nessuna carta trovata',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
      );
    }

    return GridView.builder(
      // la pagina scorre già: la griglia non deve scorrere da sola
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 104,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return CardTile(
          card: card,
          onTap: () => onTap(card),
          onLongPress: () => onLongPress(card),
        );
      },
    );
  }
}
