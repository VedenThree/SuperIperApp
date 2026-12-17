import 'package:flutter/material.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'package:superiper_app/widgets/homepage/store_badge.dart';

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
    const white = Colors.white;
    const faded = Color(0xE0FFFFFF);

    return Material(
      color: card.displayColor,
      borderRadius: BorderRadius.circular(favorite ? 20 : 18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: EdgeInsets.all(favorite ? 16 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StoreBadge(store: card.store, name: card.name, size: favorite ? 34 : 30),
                  if (favorite)
                    const Icon(Icons.star_rounded, size: 20, color: white)
                  else
                    Text(card.last4, style: const TextStyle(fontSize: 11, letterSpacing: 1, color: faded)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: favorite ? 16 : 14,
                      fontWeight: FontWeight.w700,
                      color: white,
                    ),
                  ),
                  Text(
                    favorite ? '•••• ${card.last4}' : card.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, letterSpacing: favorite ? 1 : 0, color: faded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
