import 'dart:math' show min;

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:superiper_app/models/loyalty_card.dart';
import 'package:superiper_app/providers/card_provider.dart';
import 'package:superiper_app/theme/theme.dart';
import 'package:superiper_app/utils/brightness.dart';
import 'package:superiper_app/widgets/homepage/add_card_sheet.dart';
import 'package:superiper_app/widgets/homepage/monogram.dart';
import 'package:superiper_app/widgets/settings/utils/brightness.dart';

Future<void> showCardDetailsSheet(
  BuildContext context,
  LoyaltyCard card,
  CardProvider provider,
) async {
  boostBrightnessIfEnabled();
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true, // copre anche la bottom bar della shell
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => _CardDetailsSheet(code: card.code, provider: provider),
  );
  restoreBrightness();
}

class _CardDetailsSheet extends StatefulWidget {
  const _CardDetailsSheet({required this.code, required this.provider});

  final String code;
  final CardProvider provider;

  @override
  State<_CardDetailsSheet> createState() => _CardDetailsSheetState();
}

class _CardDetailsSheetState extends State<_CardDetailsSheet> {
  // il codice identifica la carta nel provider e cambia se viene modificato
  late String _code = widget.code;

  CardProvider get provider => widget.provider;

  void _edit(BuildContext context, LoyaltyCard card) async {
    final edited = await showAddCardSheet(context, card: card);
    if (edited == null) return;
    provider.updateCard(
      card.code,
      name: edited.name,
      code: edited.code,
      category: edited.category,
      holder: edited.holder,
      color: edited.color,
      barcodeFormat: edited.barcodeFormat,
    );
    setState(() => _code = edited.code);
  }

  void _delete(BuildContext context, LoyaltyCard card) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminare la carta?'),
        content: Text('${card.name} verrà rimossa dal portafoglio.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pop();
      provider.deleteCard(card.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final card = provider.find(_code);
        if (card == null) return const SizedBox.shrink();

        final data = card.code.replaceAll(' ', '');
        final barcode = barcodeForFormat(card.barcodeFormat, data);
        final isSquare = _squareBarcodes.contains(barcode.name);

        return SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Maniglia
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outline,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(height: 14),

                // Intestazione
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dettagli carta',
                      style: titleFont(size: 20, weight: FontWeight.w600, color: colors.onSurface),
                    ),
                    Material(
                      color: colors.surfaceContainerHighest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(Icons.close_rounded, size: 20, color: colors.onSurface, semanticLabel: 'Chiudi'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Carta
                Container(
                  height: 186,
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: card.color,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Monogram(letter: card.initial, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: titleFont(size: 26, color: Colors.white),
                                ),
                                Text(
                                  card.type,
                                  style: const TextStyle(fontSize: 12, color: Color(0xE0FFFFFF)),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: Colors.white.withValues(alpha: 0.16),
                            shape: const CircleBorder(),
                            child: IconButton(
                              onPressed: () => provider.toggleFavorite(card.code),
                              tooltip: card.isFavorite ? 'Rimuovi dai preferiti' : 'Aggiungi ai preferiti',
                              icon: Icon(
                                card.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              card.category,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                          Text(
                            '•••• ${card.last4}',
                            style: const TextStyle(fontSize: 14, letterSpacing: 2, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Codice da mostrare (sempre bianco, serve allo scanner)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outline),
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Mostra il codice alla cassa',
                        style: TextStyle(fontSize: 13, color: Color(0xFF4F5F6E)),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: isSquare ? 150 : 268,
                        height: isSquare ? 150 : 76,
                        child: BarcodeWidget(
                          barcode: barcode,
                          data: data,
                          drawText: false,
                          color: Colors.black,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        groupCode(card.code, card.barcodeFormat),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                          color: Colors.black,
                        ),
                      ),
                      if (autoMaxBrightness.value) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDF5EE),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.wb_sunny_outlined, size: 14, color: Color(0xFF075C4C)),
                              SizedBox(width: 6),
                              Text(
                                'Luminosità al massimo',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF075C4C)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Informazioni
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Info(label: 'Intestatario', value: card.holder.isEmpty ? '—' : card.holder)),
                    const SizedBox(width: 12),
                    Expanded(child: _Info(label: 'Categoria', value: card.category)),
                    const SizedBox(width: 12),
                    Expanded(child: _Info(label: 'Aggiunta il', value: card.addedAt == null ? '—' : _date(card.addedAt!))),
                  ],
                ),
                const SizedBox(height: 22),

                // Modifica
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => _edit(context, card),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: colors.brightness == Brightness.dark ? colors.onSecondary : colors.tertiary,
                    ),
                    label: const Text('Modifica carta'),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.secondary,
                      foregroundColor: colors.onSecondary,
                      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton(
                    onPressed: () => _delete(context, card),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.error,
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    child: const Text('Elimina carta'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.onSurface),
        ),
      ],
    );
  }
}

const _squareBarcodes = {'QR-Code', 'Data Matrix', 'Aztec'};

/// Il simbolo da disegnare per il formato salvato. Se il formato non è
/// supportato o il codice non è valido per quel formato, usa il Code 128.
Barcode barcodeForFormat(String format, String data) {
  final barcode = switch (format) {
    'ean13' => Barcode.ean13(),
    'ean8' => Barcode.ean8(),
    'upcA' => Barcode.upcA(),
    'upcE' => Barcode.upcE(),
    'code39' => Barcode.code39(),
    'code93' => Barcode.code93(),
    'codabar' => Barcode.codabar(),
    'itf' || 'itf14' || 'itf2of5' => Barcode.itf(),
    'qrCode' => Barcode.qrCode(),
    'dataMatrix' => Barcode.dataMatrix(),
    'pdf417' => Barcode.pdf417(),
    'aztec' => Barcode.aztec(),
    _ => Barcode.code128(),
  };

  return barcode.isValid(data) ? barcode : Barcode.code128();
}

/// Il codice diviso come è stampato sulla carta per i formati a lunghezza
/// fissa, altrimenti a gruppi di 4.
String groupCode(String code, String format) {
  final c = code.replaceAll(' ', '');

  final groups = switch ((format, c.length)) {
    ('ean13', 13) => const [1, 6, 6],
    ('ean8', 8) => const [4, 4],
    ('upcA', 12) => const [1, 5, 5, 1],
    _ => null,
  };

  if (groups == null) {
    return [
      for (var i = 0; i < c.length; i += 4)
        c.substring(i, min(i + 4, c.length)),
    ].join(' ');
  }

  var start = 0;
  return [for (final length in groups) c.substring(start, start += length)]
      .join(' ');
}

const _months = ['gen', 'feb', 'mar', 'apr', 'mag', 'giu', 'lug', 'ago', 'set', 'ott', 'nov', 'dic'];

String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
