import 'dart:math' show pi;

import 'package:flutter/material.dart';
import 'package:superiper_app/theme/theme.dart';

/// Schermata mostrata quando non c'è ancora nessuna carta
class EmptyWallet extends StatelessWidget {
  const EmptyWallet({super.key, required this.onScan, required this.onAdd});

  final VoidCallback onScan;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(20, 28, 20, 0),
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.outline),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            children: [
              const _Illustration(),
              const SizedBox(height: 22),
              Text(
                'Il portafoglio è pronto',
                style: titleFont(size: 22, color: colors.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                'Aggiungi la prima carta fedeltà: inquadra il codice a barre o scrivi il numero a mano.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.5, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: onScan,
                  icon: Icon(
                    Icons.document_scanner_outlined,
                    color: isDark ? colors.onSecondary : colors.tertiary,
                  ),
                  label: const Text('Scansiona una carta'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.secondary,
                    foregroundColor: colors.onSecondary,
                    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.outline),
                    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Inserisci a mano'),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(36, 20, 36, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, size: 16, color: colors.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Le carte restano solo su questo telefono. Nessun account richiesto.',
                  style: TextStyle(fontSize: 12, height: 1.5, color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Due carte inclinate con tre lineette che escono dall'angolo
class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    // in tema scuro la carta blu notte sparirebbe sullo sfondo
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;

    return SizedBox(
      width: 220,
      height: 160,
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 36,
            child: Transform.rotate(
              angle: -14 * pi / 180,
              child: Container(
                width: 150,
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0xFFBFF0E2),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          Positioned(
            left: 44,
            top: 44,
            child: Transform.rotate(
              angle: -6 * pi / 180,
              child: Container(
                width: 156,
                height: 100,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E3A55) : const Color(0xFF0B1A2C),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.star_rounded, size: 44, color: Color(0xFF2ED3AE)),
              ),
            ),
          ),
          // lineette: centro (x, y) e inclinazione in gradi
          const _Spark(x: 189, y: 16, degrees: 0),
          const _Spark(x: 205, y: 22, degrees: 40),
          const _Spark(x: 213.6, y: 36.6, degrees: 80),
        ],
      ),
    );
  }
}

class _Spark extends StatelessWidget {
  const _Spark({required this.x, required this.y, required this.degrees});

  final double x;
  final double y;
  final double degrees;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: x - 3.5,
      top: y - 11.5,
      child: Transform.rotate(
        angle: degrees * pi / 180,
        child: Container(
          width: 7,
          height: 23,
          decoration: BoxDecoration(
            color: const Color(0xFF2ED3AE),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
