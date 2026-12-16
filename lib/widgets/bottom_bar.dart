import 'package:flutter/material.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({
    super.key,
    required this.index,
    required this.onTap,
    required this.onAdd,
  });

  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B1724) : colors.surface,
        border: Border(top: BorderSide(color: colors.outline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                label: 'Carte',
                icon: Icons.wallet_outlined,
                selectedIcon: Icons.wallet,
                selected: index == 0,
                onTap: () => onTap(0),
              ),
              // Pulsante centrale: aggiungi carta
              Material(
                color: colors.secondary,
                borderRadius: BorderRadius.circular(20),
                elevation: 6,
                shadowColor: const Color(0x660B1A2C),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: onAdd,
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: Icon(
                      Icons.add_rounded,
                      size: 30,
                      color: isDark ? colors.onSecondary : colors.tertiary,
                      semanticLabel: 'Aggiungi carta',
                    ),
                  ),
                ),
              ),
              _NavItem(
                label: 'Impostazioni',
                icon: Icons.tune_outlined,
                selectedIcon: Icons.tune,
                selected: index == 1,
                onTap: () => onTap(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 100,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? colors.primaryContainer : null,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Icon(selected ? selectedIcon : icon, size: 22, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
