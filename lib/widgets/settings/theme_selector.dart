import 'package:flutter/material.dart';
import 'package:superiper_app/theme/theme_controller.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  static const _options = {
    ThemeMode.system: 'Sistema',
    ThemeMode.light: 'Chiaro',
    ThemeMode.dark: 'Scuro',
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        return Container(
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              for (final entry in _options.entries)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => themeMode.value = entry.key,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: entry.key == mode ? cs.surface : null,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: entry.key == mode
                            ? const [BoxShadow(color: Color(0x1F0B1A2C), blurRadius: 3, offset: Offset(0, 1))]
                            : null,
                      ),
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: entry.key == mode ? cs.onSurface : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
