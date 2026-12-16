import 'package:flutter/material.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final List<int> counts;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isSelected = categories[i] == selected;
          final fg = isSelected ? colors.onSecondary : colors.onSurface;
          return Material(
            color: isSelected ? colors.secondary : colors.surface,
            shape: StadiumBorder(
              side: BorderSide(color: isSelected ? colors.secondary : colors.outline),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onSelected(categories[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Text(
                      categories[i],
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${counts[i]}',
                      style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.75)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
