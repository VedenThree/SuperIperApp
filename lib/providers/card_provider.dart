import 'package:flutter/foundation.dart';
import 'package:superiper_app/models/loyalty_card.dart';

class CardProvider extends ChangeNotifier {
  final List<LoyaltyCard> _cards = [];

  List<LoyaltyCard> get cards => List.unmodifiable(_cards);

  List<LoyaltyCard> get favorites =>
      _cards.where((c) => c.isFavorite).toList();

  void addCard(LoyaltyCard card) {
    _cards.add(card);
    notifyListeners();
  }

  void updateCard(LoyaltyCard oldCard, LoyaltyCard newCard) {
    final i = _cards.indexOf(oldCard);
    if (i == -1) return;
    _cards[i] = newCard;
    notifyListeners();
  }

  void toggleFavorite(LoyaltyCard card) {
    updateCard(card, card.copyWith(isFavorite: !card.isFavorite));
  }

  void removeCard(LoyaltyCard card) {
    _cards.remove(card);
    notifyListeners();
  }

  // Cerca la versione aggiornata di una carta (es. dopo aver cambiato il preferito)
  LoyaltyCard? find(DateTime addedAt) {
    for (final c in _cards) {
      if (c.addedAt == addedAt) return c;
    }
    return null;
  }
}
