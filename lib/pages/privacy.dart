import 'package:flutter/material.dart';
import 'package:superiper_app/theme/theme.dart';

/// Informativa sulla privacy, mostrata dalle impostazioni.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context, rootNavigator: true)
      .push(MaterialPageRoute<void>(builder: (_) => const PrivacyPage()));

  static const _sections = [
    (
      'Dove sono le tue carte',
      'Le carte che aggiungi (nome, codice, intestatario, categoria e colore) sono salvate '
          'solo su questo dispositivo. FedelTea non ha un server e non invia le carte a nessuno.',
    ),
    (
      'Fotocamera',
      'La fotocamera serve solo a leggere il codice a barre quando aggiungi una carta. '
          'Le immagini vengono analizzate sul dispositivo e non vengono salvate né inviate.',
    ),
    (
      'Niente account, pubblicità o statistiche',
      'Non serve registrarsi. L\'app non mostra pubblicità e non raccoglie statistiche '
          'sull\'uso né dati per tracciarti.',
    ),
    (
      'Impostazioni',
      'Le tue preferenze (tema, luminosità, schermo acceso, intestatario predefinito) '
          'restano anch\'esse sul dispositivo.',
    ),
    (
      'Cancellare i dati',
      'Puoi eliminare una carta in qualsiasi momento dai suoi dettagli. Disinstallando '
          'l\'app vengono cancellati tutti i dati salvati sul dispositivo.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Informativa sulla privacy',
          style: titleFont(size: 20, weight: FontWeight.w600, color: colors.onSurface),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            for (final (title, body) in _sections) ...[
              Text(
                title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                body,
                style: TextStyle(fontSize: 14, height: 1.5, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 22),
            ],
          ],
        ),
      ),
    );
  }
}
