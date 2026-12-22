import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:fedeltea/widgets/homepage/scanner_page.dart';

/// Fa scegliere una foto dalla galleria e ne legge il codice a barre.
/// Restituisce null se l'utente annulla o se nella foto non c'è un codice;
/// in quest'ultimo caso lo dice con un avviso.
Future<ScannedCode?> scanFromGallery(BuildContext context) async {
  final XFile? image;
  try {
    image = await ImagePicker().pickImage(source: ImageSource.gallery);
  } catch (_) {
    if (context.mounted) {
      await _showMessage(context, 'Non è stato possibile aprire la galleria.');
    }
    return null;
  }
  if (image == null) return null;

  final controller = MobileScannerController(autoStart: false);
  BarcodeCapture? capture;
  try {
    capture = await controller.analyzeImage(image.path);
  } catch (_) {
    capture = null;
  } finally {
    await controller.dispose();
  }

  final code = capture?.barcodes
      .map((b) => normalizeScannedCode(b.rawValue, b.format))
      .whereType<ScannedCode>()
      .firstOrNull;

  if (code == null && context.mounted) {
    await _showMessage(
      context,
      'Nessun codice a barre trovato nella foto. Prova con un\'immagine '
      'più nitida, in cui il codice si veda per intero.',
    );
  }
  return code;
}

Future<void> _showMessage(BuildContext context, String message) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    builder: (context) => AlertDialog(
      title: const Text('Codice non letto'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
