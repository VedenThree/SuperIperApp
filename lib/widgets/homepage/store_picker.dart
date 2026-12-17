import 'package:flutter/material.dart';
import 'package:superiper_app/data/stores.dart';
import 'package:superiper_app/theme/theme.dart';
import 'package:superiper_app/widgets/homepage/store_badge.dart';

/// Scelta fatta nel selettore: [store] è null per "Altro negozio".
typedef StoreChoice = ({Store? store});

/// Apre l'elenco dei negozi. Restituisce null se il popup viene chiuso.
Future<StoreChoice?> showStorePicker(BuildContext context, {Store? selected}) {
  return showModalBottomSheet<StoreChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StorePicker(selected: selected),
  );
}

class _StorePicker extends StatefulWidget {
  const _StorePicker({this.selected});

  final Store? selected;

  @override
  State<_StorePicker> createState() => _StorePickerState();
}

class _StorePickerState extends State<_StorePicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Store> get _filtered {
    final q = normalizeStoreText(_search.text);
    if (q.isEmpty) return stores;
    return stores.where((s) => normalizeStoreText(s.name).contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 1,
      expand: false,
      builder: (context, scroll) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: colors.outline, borderRadius: BorderRadius.circular(100)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scegli il negozio',
                    style: titleFont(size: 20, weight: FontWeight.w600, color: colors.onSurface),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, size: 20, color: colors.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _search,
                            onChanged: (_) => setState(() {}),
                            cursorColor: colors.primary,
                            style: TextStyle(fontSize: 15, color: colors.onSurface),
                            decoration: InputDecoration.collapsed(
                              hintText: 'Cerca un negozio',
                              hintStyle: TextStyle(fontSize: 15, color: colors.onSurfaceVariant),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                children: [
                  for (final s in _filtered)
                    _StoreRow(
                      leading: s.logo != null
                          ? StoreBadge(store: s, name: s.name, size: 34)
                          : Container(
                              width: 68,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(10)),
                              child: Text(
                                s.initial,
                                style: titleFont(size: 17, color: Colors.white),
                              ),
                            ),
                      title: s.name,
                      subtitle: s.category,
                      selected: s == widget.selected,
                      onTap: () => Navigator.of(context).pop<StoreChoice>((store: s)),
                    ),
                  _StoreRow(
                    leading: SizedBox(
                      width: 68,
                      height: 34,
                      child: Icon(Icons.add_business_outlined, color: colors.onSurfaceVariant),
                    ),
                    title: 'Altro negozio',
                    subtitle: 'Non è in elenco: scrivi il nome e scegli il colore',
                    selected: false,
                    onTap: () => Navigator.of(context).pop<StoreChoice>((store: null)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreRow extends StatelessWidget {
  const _StoreRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.surfaceContainerHighest : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              // il logo sta su fondo bianco: un bordo lo stacca dal tema chiaro
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: colors.outline),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: leading,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.onSurface),
                    ),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_rounded, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
