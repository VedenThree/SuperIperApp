import 'package:flutter/material.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'package:superiper_app/providers/card_provider.dart';
import 'package:superiper_app/theme/theme.dart';
import 'package:superiper_app/widgets/brand_logo.dart';
import 'package:superiper_app/widgets/homepage/add_card_sheet.dart';
import 'package:superiper_app/widgets/homepage/card_detail_sheet.dart';
import 'package:superiper_app/widgets/homepage/card_grid.dart';
import 'package:superiper_app/widgets/homepage/card_search_bar.dart';
import 'package:superiper_app/widgets/homepage/card_tile.dart';
import 'package:superiper_app/widgets/homepage/category_chips.dart';
import 'package:superiper_app/widgets/homepage/empty_wallet.dart';

class HomePage extends StatefulWidget {
  final CardProvider cardProvider;

  const HomePage({super.key, required this.cardProvider});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _all = 'Tutte';

  final _searchController = TextEditingController();
  String _query = '';
  String _category = _all;
  bool _sortByName = true; // false = più recenti prima

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LoyaltyCard> _filter(List<LoyaltyCard> all) {
    final q = _query.trim().toLowerCase();
    final result = all
        .where((c) => _category == _all || c.category == _category)
        .where((c) => q.isEmpty || c.name.toLowerCase().contains(q))
        .toList();
    if (_sortByName) {
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else {
      // le carte di esempio (senza data) vanno in fondo
      final old = DateTime(2000);
      result.sort((a, b) => (b.addedAt ?? old).compareTo(a.addedAt ?? old));
    }
    return result;
  }

  void _updateQuery(String value) => setState(() => _query = value);

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _addCard({bool scan = false}) async {
    final card = await showAddCardSheet(context, scan: scan);
    if (card == null) return;

    final ok = await widget.cardProvider.addCard(card);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Questa carta è già presente.')),
      );
    }
  }

  void _openCard(LoyaltyCard card) {
    showCardDetailsSheet(context, card, widget.cardProvider);
  }

  void _toggleFavorite(LoyaltyCard card) {
    widget.cardProvider.toggleFavorite(card.code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(card.isFavorite
            ? '${card.name} tolta dai preferiti'
            : '${card.name} aggiunta ai preferiti'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.cardProvider,
          builder: (context, _) {
            final all = widget.cardProvider.cards;
            final favorites = widget.cardProvider.favorites;
            final shown = _filter(all);
            final showFavorites = _category == _all && _query.isEmpty && favorites.isNotEmpty;

            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                // Logo e ordinamento
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BrandLogo(),
                      if (all.isNotEmpty)
                        OutlinedButton(
                          onPressed: () => setState(() => _sortByName = !_sortByName),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            backgroundColor: colors.surface,
                            foregroundColor: colors.onSurface,
                            side: BorderSide(color: colors.outline),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.swap_vert_rounded, size: 20),
                              const SizedBox(width: 4),
                              Text(_sortByName ? 'A–Z' : 'Recenti', style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // Titolo
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Le tue carte',
                        style: titleFont(size: 30, color: colors.onSurface).copyWith(letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        all.isEmpty
                            ? 'Tutte le tue carte. Un solo posto.'
                            : all.length == 1
                                ? '1 carta fedeltà, sempre con te'
                                : '${all.length} carte fedeltà, sempre con te',
                        style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),

                if (all.isEmpty)
                  EmptyWallet(
                    onScan: () => _addCard(scan: true),
                    onAdd: _addCard,
                  )
                else ...[
                  CardSearchBar(
                    controller: _searchController,
                    query: _query,
                    onChanged: _updateQuery,
                    onClear: _clearSearch,
                  ),
                  CategoryChips(
                    categories: [_all, ...cardCategories],
                    counts: [
                      all.length,
                      for (final c in cardCategories) all.where((card) => card.category == c).length,
                    ],
                    selected: _category,
                    onSelected: (c) => setState(() => _category = c),
                  ),

                  // Preferiti
                  if (showFavorites) ...[
                    const _SectionTitle(title: 'Preferiti'),
                    SizedBox(
                      height: 118,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: favorites.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, i) => SizedBox(
                          width: 200,
                          child: CardTile(
                            card: favorites[i],
                            favorite: true,
                            onTap: () => _openCard(favorites[i]),
                            onLongPress: () => _toggleFavorite(favorites[i]),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // Tutte le carte
                  _SectionTitle(
                    title: _category == _all ? 'Tutte le carte' : _category,
                    hint: 'Tieni premuta una carta per fissarla',
                  ),
                  CardGrid(
                    cards: shown,
                    onTap: _openCard,
                    onLongPress: _toggleFavorite,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: titleFont(size: 18, weight: FontWeight.w600, color: colors.onSurface)),
          if (hint != null)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  hint!,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
