import 'package:flutter/material.dart';
import 'package:fedeltea/models/loyalty_card.dart';
import 'package:fedeltea/theme/theme.dart';
import 'package:fedeltea/utils/card_share.dart';
import 'package:fedeltea/data/stores.dart';
import 'package:fedeltea/widgets/homepage/gallery_scan.dart';
import 'package:fedeltea/widgets/homepage/scanner_page.dart';
import 'package:fedeltea/widgets/homepage/store_logo.dart';
import 'package:fedeltea/widgets/homepage/store_picker.dart';
import 'package:fedeltea/widgets/settings/utils/default_holder_controller.dart';

/// Apre il popup dal basso. Restituisce la carta, o null se chiuso.
/// Se [card] è passata, il popup serve a modificarla.
/// Con [scan] apre subito la fotocamera.
Future<LoyaltyCard?> showAddCardSheet(
  BuildContext context, {
  LoyaltyCard? card,
  bool scan = false,
}) {
  return showModalBottomSheet<LoyaltyCard>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AddCardSheet(card: card, scan: scan),
  );
}

enum _InputMode { scan, gallery, manual }

class AddCardSheet extends StatefulWidget {
  const AddCardSheet({super.key, this.card, this.scan = false});

  final LoyaltyCard? card;
  final bool scan;

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  // negozio dell'elenco; se è null e [_other] è vero, è un "Altro negozio"
  late Store? _selectedStore = widget.card?.store;
  late bool _other = widget.card != null && widget.card!.store == null;

  // nome scritto a mano, solo per "Altro negozio"
  late final _store = TextEditingController(text: _other ? widget.card!.name : '');
  late final _number = TextEditingController(text: widget.card?.code ?? '');
  late final _holder = TextEditingController(
    text: widget.card?.holder ?? defaultHolderName.value,
  );
  _InputMode _mode = _InputMode.manual;

  // formato del codice letto dallo scanner (per disegnare il codice giusto)
  late String _barcodeFormat = widget.card?.barcodeFormat ?? 'CODE_128';
  late String? _scannedValue = widget.card?.code;
  late String _category = cardCategories.contains(widget.card?.category)
      ? widget.card!.category
      : cardCategories.first;
  late Color _color = widget.card?.color ?? cardColors.first;

  bool get _isEdit => widget.card != null;

  @override
  void initState() {
    super.initState();
    if (widget.scan) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scan());
    }
  }

  Future<void> _scan() async {
    setState(() => _mode = _InputMode.scan);
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(builder: (_) => const ScannerPage()),
    );
    if (!mounted) return;

    setState(() => _mode = _InputMode.manual);
    if (result == null) return;
    _applyCode(result['barcode']!, result['format'] ?? 'CODE_128');
  }

  Future<void> _fromGallery() async {
    FocusScope.of(context).unfocus();
    setState(() => _mode = _InputMode.gallery);
    final code = await scanFromGallery(context);
    if (!mounted) return;

    setState(() => _mode = _InputMode.manual);
    if (code == null) return;
    _applyCode(code.value, code.format);
  }

  /// Usa il codice letto: se è il QR di una carta condivisa compila tutto
  /// il modulo, altrimenti solo il numero.
  void _applyCode(String value, String format) {
    if (!isSharedCard(value)) {
      setState(() {
        _number.text = value;
        _scannedValue = value;
        _barcodeFormat = format;
      });
      return;
    }

    final shared = decodeSharedCard(value);
    if (shared == null) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Carta non letta'),
          content: const Text(
            'Questa carta è stata condivisa da una versione più nuova di '
            'FedelTea. Aggiorna l\'app e riprova.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _selectedStore = shared.store;
      _other = shared.store == null;
      _store.text = _other ? shared.name : '';
      _number.text = shared.code;
      _scannedValue = shared.code;
      _barcodeFormat = shared.barcodeFormat;
      _holder.text = shared.holder;
      _category = shared.category;
      _color = shared.color;
    });
  }

  // se il numero è stato cambiato a mano dopo la scansione, torna al Code 128
  String get _format =>
      _number.text.trim() == _scannedValue ? _barcodeFormat : 'CODE_128';

  String get _name => _selectedStore?.name ?? _store.text.trim();

  Color get _cardColor => _selectedStore?.color ?? _color;

  bool get _canSubmit =>
      (_selectedStore != null || (_other && _store.text.trim().isNotEmpty)) &&
      _number.text.trim().isNotEmpty;

  Future<void> _pickStore() async {
    FocusScope.of(context).unfocus();
    final choice = await showStorePicker(context, selected: _selectedStore);
    if (choice == null || !mounted) return;
    setState(() {
      _selectedStore = choice.store;
      _other = choice.store == null;
      // la categoria del negozio è solo una proposta: si può cambiare
      if (choice.store != null) _category = choice.store!.category;
    });
  }

  @override
  void dispose() {
    _store.dispose();
    _number.dispose();
    _holder.dispose();
    super.dispose();
  }

  void _submit() {
    final old = widget.card;
    final card = old == null
        ? LoyaltyCard(
            name: _name,
            code: _number.text.trim(),
            category: _category,
            storeId: _selectedStore?.id,
            color: _color,
            holder: _holder.text.trim(),
            barcodeFormat: _format,
            addedAt: DateTime.now(),
          )
        : old.copyWith(
            name: _name,
            code: _number.text.trim(),
            category: _category,
            storeId: _selectedStore?.id,
            color: _color,
            holder: _holder.text.trim(),
            barcodeFormat: _format,
          );
    Navigator.of(context).pop(card);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hintStyle = TextStyle(fontSize: 15, color: colors.onSurfaceVariant);
    final valueStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: colors.onSurface);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Maniglia
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outline,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Intestazione
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEdit ? 'Modifica carta' : 'Nuova carta',
                    style: titleFont(size: 20, weight: FontWeight.w600, color: colors.onSurface),
                  ),
                  _CloseButton(onTap: () => Navigator.of(context).pop()),
                ],
              ),
              const SizedBox(height: 14),

              // Metodo di inserimento
              Container(
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Segment(
                        label: 'Scansiona',
                        icon: Icons.document_scanner_outlined,
                        selected: _mode == _InputMode.scan,
                        onTap: _scan,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _Segment(
                        label: 'Galleria',
                        icon: Icons.photo_library_outlined,
                        selected: _mode == _InputMode.gallery,
                        onTap: _fromGallery,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _Segment(
                        label: 'A mano',
                        icon: Icons.edit_outlined,
                        selected: _mode == _InputMode.manual,
                        onTap: () => setState(() => _mode = _InputMode.manual),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Anteprima della carta
              ListenableBuilder(
                listenable: _store,
                builder: (context, _) => _Preview(
                  store: _selectedStore,
                  name: _name,
                  color: _cardColor,
                ),
              ),
              const SizedBox(height: 16),

              // Negozio (obbligatorio)
              _Field(
                label: 'Negozio',
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _pickStore,
                    child: _FieldBox(
                      icon: Icons.expand_more_rounded,
                      child: Text(
                        _selectedStore?.name ?? (_other ? 'Altro negozio' : 'Scegli il negozio'),
                        style: _selectedStore != null || _other ? valueStyle : hintStyle,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (_other) ...[
                _Field(
                  label: 'Nome del negozio',
                  child: _FieldBox(
                    icon: Icons.storefront_outlined,
                    child: TextField(
                      controller: _store,
                      textCapitalization: TextCapitalization.words,
                      cursorColor: colors.primary,
                      style: valueStyle,
                      decoration: InputDecoration.collapsed(
                        hintText: 'Es. Natura Bio',
                        hintStyle: hintStyle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              _Field(
                label: 'Numero della carta',
                child: _FieldBox(
                  icon: Icons.view_week_outlined,
                  child: TextField(
                    controller: _number,
                    keyboardType: TextInputType.number,
                    cursorColor: colors.primary,
                    style: valueStyle.copyWith(letterSpacing: 1),
                    decoration: InputDecoration.collapsed(
                      hintText: '9820 4512 7308 64',
                      hintStyle: hintStyle,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _Field(
                label: 'Intestatario',
                child: _FieldBox(
                  icon: Icons.person_outline,
                  child: TextField(
                    controller: _holder,
                    textCapitalization: TextCapitalization.words,
                    cursorColor: colors.primary,
                    style: valueStyle,
                    decoration: InputDecoration.collapsed(
                      hintText: 'Nome e cognome',
                      hintStyle: hintStyle,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Categoria
              _Field(
                label: 'Categoria',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in cardCategories)
                      _Chip(
                        label: c,
                        selected: c == _category,
                        onTap: () => setState(() => _category = c),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Colore: per i negozi dell'elenco è quello del negozio
              if (_other) ...[
                _Field(
                  label: 'Colore',
                  child: Wrap(
                    spacing: 10,
                    children: [
                      for (final c in cardColors)
                        _Swatch(
                          color: c,
                          selected: c == _color,
                          onTap: () => setState(() => _color = c),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 10),

              // Azione principale
              ListenableBuilder(
                listenable: Listenable.merge([_store, _number]),
                builder: (context, _) => Opacity(
                  opacity: _canSubmit ? 1 : 0.5,
                  child: Material(
                    color: colors.secondary,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _canSubmit ? _submit : null,
                      child: SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isEdit ? Icons.check_rounded : Icons.add_rounded,
                              size: 22,
                              color: colors.brightness == Brightness.dark ? colors.onSecondary : colors.tertiary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _isEdit ? 'Salva modifiche' : 'Salva carta',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: colors.onSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.close_rounded, size: 20, color: colors.onSurface, semanticLabel: 'Chiudi'),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.store, required this.name, required this.color});

  final Store? store;
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fg = onCardColor(color);
    return Container(
      height: 108,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: isLightCard(color) ? Border.all(color: Theme.of(context).colorScheme.outline) : null,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 72, vertical: 20),
              child: StoreLogo(store: store, name: name, background: color),
            ),
          ),
          Positioned(
            top: 10,
            right: 14,
            child: Text('Anteprima', style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.7))),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.onSurface : colors.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.surface : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected
              ? const [BoxShadow(color: Color(0x1F0B1A2C), blurRadius: 3, offset: Offset(0, 1))]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.secondary : colors.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? colors.secondary : colors.outline)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? colors.onSecondary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? Colors.white : color, width: 3),
          boxShadow: selected ? [BoxShadow(color: color, spreadRadius: 2)] : null,
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.onSurface),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child, required this.icon});

  final Widget child;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(child: child),
          const SizedBox(width: 8),
          Icon(icon, size: 18, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}
