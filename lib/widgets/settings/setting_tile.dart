import 'package:flutter/material.dart';

class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.rowChild,
    this.columnChild,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? rowChild; // a destra di titolo/sottotitolo
  final Widget? columnChild; // sotto titolo/sottotitolo
  final VoidCallback? onTap; // se presente la riga è toccabile, con la freccia a destra

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ],
    );

    final trailing = rowChild ??
        (onTap != null ? Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant) : null);

    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: cs.primary),
              ),
              const SizedBox(width: 14),
              Expanded(child: header),
              if (trailing != null) ...[const SizedBox(width: 12), trailing],
            ],
          ),
          if (columnChild != null) ...[
            const SizedBox(height: 14),
            columnChild!,
          ],
        ],
      ),
    );

    if (onTap == null) return content;

    // Material trasparente: l'effetto al tocco si vede sopra lo sfondo del gruppo
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
