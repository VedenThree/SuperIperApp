import 'package:flutter/material.dart';
import 'package:superiper_app/widgets/app_bar.dart';
import 'package:superiper_app/widgets/brand_logo.dart';
import 'package:superiper_app/widgets/settings/brightness_selector.dart';
import 'package:superiper_app/widgets/settings/setting_group.dart';
import 'package:superiper_app/widgets/settings/setting_tile.dart';
import 'package:superiper_app/widgets/settings/theme_selector.dart';
import 'package:superiper_app/widgets/settings/default_holder_selector.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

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
                onTap: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Le donazioni arriveranno presto')),
                  ),
              ),
            ],
          ),

          // Informazioni sull'app
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              'INFORMAZIONI SULL\'APP',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1A2C),
              borderRadius: BorderRadius.circular(20),
              border: colors.brightness == Brightness.dark ? Border.all(color: colors.outline) : null,
            ),
            child: const Row(
              children: [
                BrandIcon(size: 52),
                SizedBox(width: 14),
                Expanded(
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
                Text('v1.0.0', style: TextStyle(fontSize: 12, color: Color(0xFFB8C7D3))),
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
