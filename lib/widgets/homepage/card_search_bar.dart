import 'package:flutter/material.dart';

class CardSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const CardSearchBar({
    super.key,
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        height: 50,
        padding: const EdgeInsets.only(left: 16, right: 4),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.outline),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: 20, color: colors.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                cursorColor: colors.primary,
                style: TextStyle(fontSize: 15, color: colors.onSurface),
                decoration: InputDecoration.collapsed(
                  hintText: 'Cerca una carta',
                  hintStyle: TextStyle(fontSize: 15, color: colors.onSurfaceVariant),
                ),
              ),
            ),
            if (query.isNotEmpty)
              IconButton(
                icon: Icon(Icons.close, size: 20, color: colors.onSurfaceVariant),
                tooltip: 'Cancella ricerca',
                onPressed: onClear,
              ),
          ],
        ),
      ),
    );
  }
}
