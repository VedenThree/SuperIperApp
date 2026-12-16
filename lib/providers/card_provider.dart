import 'package:flutter/material.dart';
import 'package:superiper_app/features/cards/data/card_repository.dart';
import 'package:superiper_app/models/loyalty_card.dart';

class CardProvider extends ChangeNotifier {
  CardProvider({CardRepository? repository})
    : _repository = repository ?? CardRepository();

  final CardRepository _repository;

  final List<LoyaltyCard> _cards = [];

  Future<void> load() async {
    _cards
      ..clear()
      ..addAll(await _repository.getAll());
    notifyListeners();
  }

  List<LoyaltyCard> get cards => List.unmodifiable(_cards);

  List<LoyaltyCard> get favorites =>
      _cards.where((c) => c.isFavorite).toList(growable: false);

  bool isFavorite(String code) =>
      _cards.any((c) => c.code == code && c.isFavorite);

  LoyaltyCard? find(String code) {
    for (final c in _cards) {
      if (c.code == code) return c;
    }
    return null;
  }

  Future<bool> addCard(LoyaltyCard card) async {
    try {
      await _repository.insert(card);
    } catch (e) {
      debugPrint('Errore salvataggio carta: $e');
      return false; // per esempio carta già presente
    }
    _cards.add(card);
    notifyListeners();
    return true;
  }

  Future<void> updateCard(
    String originalCode, {
    String? name,
    String? code,
    String? category,
    String? holder,
    String? type,
    String? barcodeFormat,
    Color? color,
    bool? isFavorite,
  }) async {
    final i = _cards.indexWhere((c) => c.code == originalCode);
    if (i == -1) return;

    final updated = _cards[i].copyWith(
      name: name,
      code: code,
      category: category,
      holder: holder,
      type: type,
      barcodeFormat: barcodeFormat,
      color: color,
      isFavorite: isFavorite,
    );
    await _repository.update(originalCode, updated);
    _cards[i] = updated;
    notifyListeners();
  }

  Future<void> deleteCard(String code) async {
    final i = _cards.indexWhere((c) => c.code == code);
    if (i == -1) return;

    await _repository.delete(code);
    _cards.removeAt(i);
    notifyListeners();
  }

  Future<void> toggleFavorite(String code) async {
    final i = _cards.indexWhere((c) => c.code == code);
    if (i == -1) return;

    final updated = _cards[i].copyWith(isFavorite: !_cards[i].isFavorite);
    await _repository.update(code, updated);
    _cards[i] = updated;
    notifyListeners();
  }
}
