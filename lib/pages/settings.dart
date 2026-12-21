import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:superiper_app/pages/privacy.dart';
import 'package:superiper_app/widgets/app_bar.dart';
import 'package:superiper_app/widgets/brand_logo.dart';
import 'package:superiper_app/widgets/settings/brightness_selector.dart';
import 'package:superiper_app/widgets/settings/keep_screen_on_selector.dart';
import 'package:superiper_app/widgets/settings/setting_group.dart';
import 'package:superiper_app/widgets/settings/setting_tile.dart';
import 'package:superiper_app/widgets/settings/theme_selector.dart';
import 'package:superiper_app/widgets/settings/default_holder_selector.dart';

/// Versione dell'app letta dal pubspec (es. "1.0.0"); null se non disponibile.
Future<String?> _appVersion() => PackageInfo.fromPlatform()
    .then<String?>((info) => info.version)
    .catchError((_) => null);

class Settings extends StatelessWidget {
  const Settings({super.key});

  // Messaggio per le voci non ancora attive
  static void _comingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<void> _openLicenses(BuildContext context) async {
    final version = await _appVersion();
    if (!context.mounted) return;
    showLicensePage(
      context: context,
      useRootNavigator: true,
      applicationName: 'FedelTea',
      applicationVersion: version,
      applicationIcon: const Padding(
        padding: EdgeInsets.all(12),
        child: BrandIcon(size: 56),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const StandardAppBar(
        title: 'Impostazioni',
        subtitle: 'Aspetto e comportamento dell\'app',
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SettingsGroup(
            title: 'Aspetto',
            children: [
              SettingTile(
                title: 'Tema',
                subtitle: 'Scegli l\'aspetto dell\'app',
                icon: Icons.contrast_rounded,
                columnChild: ThemeSelector(),
              ),
            ],
          ),
          const SettingsGroup(
            title: 'Carte',
            children: [
              SettingTile(
                title: 'Luminosità automatica',
                subtitle: 'Al massimo quando mostri il codice',
                icon: Icons.wb_sunny_outlined,
                rowChild: BrightnessSelector(),
              ),
              SettingTile(
                title: 'Schermo sempre acceso',
                subtitle: 'Non si spegne mentre mostri il codice',
                icon: Icons.screen_lock_portrait_outlined,
                rowChild: KeepScreenOnSelector(),
              ),
              SettingTile(
                title: 'Intestatario predefinito',
                subtitle: 'Proposto per le nuove carte',
                icon: Icons.person_outline,
                rowChild: DefaultHolderSelector(),
              ),
            ],
          ),
          SettingsGroup(
            title: 'Supporta il progetto',
            children: [
              SettingTile(
                title: 'Fai una donazione',
                subtitle: 'Aiutaci a far crescere l\'app',
                icon: Icons.favorite_outline_rounded,
                // TODO: collegare le donazioni (Play Store o sito esterno)
                onTap: () => _comingSoon(context, 'Le donazioni arriveranno presto'),
              ),
              SettingTile(
                title: 'Valuta l\'app',
                subtitle: 'Lascia una recensione sul Play Store',
                icon: Icons.star_outline_rounded,
                // TODO: aprire la pagina del Play Store quando l'app sarà pubblicata
                onTap: () => _comingSoon(context, 'Potrai valutare l\'app quando sarà sul Play Store'),
              ),
            ],
          ),
          SettingsGroup(
            title: 'Informazioni',
            children: [
              SettingTile(
                title: 'Contatti e feedback',
                subtitle: 'Segnala un problema o suggerisci un\'idea',
                icon: Icons.mail_outline_rounded,
                // TODO: aprire una mail all'indirizzo di contatto
                onTap: () => _comingSoon(context, 'I contatti arriveranno presto'),
              ),
              SettingTile(
                title: 'Informativa sulla privacy',
                subtitle: 'Come vengono trattati i tuoi dati',
                icon: Icons.privacy_tip_outlined,
                onTap: () => PrivacyPage.open(context),
              ),
              SettingTile(
                title: 'Licenze open source',
                subtitle: 'Le librerie usate dall\'app',
                icon: Icons.description_outlined,
                onTap: () => _openLicenses(context),
              ),
            ],
          ),

          // Logo e versione dell'app
          Container(
            margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1A2C),
              borderRadius: BorderRadius.circular(20),
              border: colors.brightness == Brightness.dark ? Border.all(color: colors.outline) : null,
            ),
            child: Row(
              children: [
                const BrandIcon(size: 52),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BrandLogo(showIcon: false, textSize: 20, onDark: true),
                      Text(
                        'Tutte le tue carte. Un solo posto.',
                        style: TextStyle(fontSize: 12, color: Color(0xFFB8C7D3)),
                      ),
                    ],
                  ),
                ),
                const _VersionText(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Text(
              'Le carte sono salvate solo su questo dispositivo.',
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// La versione dell'app, letta una volta sola all'apertura della pagina.
class _VersionText extends StatefulWidget {
  const _VersionText();

  @override
  State<_VersionText> createState() => _VersionTextState();
}

class _VersionTextState extends State<_VersionText> {
  final Future<String?> _version = _appVersion();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _version,
      builder: (context, snapshot) => Text(
        snapshot.data == null ? '' : 'v${snapshot.data}',
        style: const TextStyle(fontSize: 12, color: Color(0xFFB8C7D3)),
      ),
    );
  }
}
