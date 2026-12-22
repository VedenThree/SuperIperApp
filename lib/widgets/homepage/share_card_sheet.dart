import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fedeltea/models/loyalty_card.dart';
import 'package:fedeltea/theme/theme.dart';
import 'package:fedeltea/widgets/homepage/card_barcode.dart';
import 'package:fedeltea/widgets/homepage/card_detail_sheet.dart';
import 'package:fedeltea/widgets/homepage/store_logo.dart';

/// Mostra l'immagine della carta da condividere e il pulsante per inviarla.
Future<void> showShareCardSheet(BuildContext context, LoyaltyCard card) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => _ShareCardSheet(card: card),
  );
}

class _ShareCardSheet extends StatefulWidget {
  const _ShareCardSheet({required this.card});

  final LoyaltyCard card;

  @override
  State<_ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<_ShareCardSheet> {
  final _imageKey = GlobalKey();
  bool _sharing = false;

  LoyaltyCard get card => widget.card;

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _imageKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 4);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) throw StateError('immagine vuota');

      await SharePlus.instance.share(
        ShareParams(
          text: 'Ti condivido la carta ${card.name} da FedelTea',
          files: [
            XFile.fromData(bytes.buffer.asUint8List(), mimeType: 'image/png'),
          ],
          fileNameOverrides: const ['carta_fedeltea.png'],
        ),
      );
    } catch (e) {
      debugPrint('Errore condivisione carta: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Non è stato possibile condividere la carta.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
                  'Condividi carta',
                  style: titleFont(
                    size: 20,
                    weight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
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
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: colors.onSurface,
                        semanticLabel: 'Chiudi',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // L'immagine condivisa: la carta su un fondo pieno, perché gli
            // angoli trasparenti su WhatsApp diventerebbero neri.
            RepaintBoundary(
              key: _imageKey,
              child: ColoredBox(
                color: colors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _SharedCardImage(card: card),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Chi la riceve può aggiungerla a FedelTea dalla Galleria.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _sharing ? null : _share,
                icon: Icon(
                  Icons.share_outlined,
                  size: 18,
                  color: colors.brightness == Brightness.dark
                      ? colors.onSecondary
                      : colors.tertiary,
                ),
                label: const Text('Invia su WhatsApp o altre app'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.secondary,
                  foregroundColor: colors.onSecondary,
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La carta come appare nell'app con sotto il suo codice a barre, quello
/// che si mostra alla cassa: chi la riceve lo legge dalla Galleria.
class _SharedCardImage extends StatelessWidget {
  const _SharedCardImage({required this.card});

  final LoyaltyCard card;

  @override
  Widget build(BuildContext context) {
    final color = card.displayColor;
    final outline = Theme.of(context).colorScheme.outline;
    final data = card.code.replaceAll(' ', '');
    final barcode = barcodeForFormat(card.barcodeFormat, data);
    final isSquare = _squareBarcodes.contains(barcode.name);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            border: isLightCard(color) ? Border.all(color: outline) : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 28),
          child: StoreLogo(
            store: card.store,
            name: card.name,
            background: color,
            textSize: 28,
          ),
        ),
        const SizedBox(height: 12),
        // Codice sempre nero su bianco, perché si legga bene
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: outline),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              SizedBox(
                width: isSquare ? 150 : 268,
                height: isSquare ? 150 : 76,
                child: CardBarcode(barcode: barcode, data: data),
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
            ],
          ),
        ),
      ],
    );
  }
}

const _squareBarcodes = {'QR-Code', 'Data Matrix', 'Aztec'};
