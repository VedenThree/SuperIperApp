import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:superiper_app/theme/theme.dart';

class BrandIcon extends StatelessWidget {
  const BrandIcon({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/brand/fedeltea_icon.svg',
      width: size,
      height: size,
    );
  }
}

/// Icona + scritta "FedelTea"
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.iconSize = 36, this.textSize = 23, this.onDark = false, this.showIcon = true});

  final double iconSize;
  final double textSize;
  final bool onDark; // scritta bianca, per sfondi scuri
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = onDark || colors.brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon) ...[
          BrandIcon(size: iconSize),
          const SizedBox(width: 10),
        ],
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Fedel', style: TextStyle(color: onDark ? Colors.white : colors.onSurface)),
              TextSpan(
                text: 'Tea',
                style: TextStyle(color: isDark ? const Color(0xFF2ED3AE) : const Color(0xFF0E9C80)),
              ),
            ],
          ),
          style: titleFont(size: textSize).copyWith(letterSpacing: -0.3),
        ),
      ],
    );
  }
}
