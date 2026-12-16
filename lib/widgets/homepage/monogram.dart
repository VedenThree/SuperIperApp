import 'package:flutter/material.dart';
import 'package:superiper_app/theme/theme.dart';

/// Iniziale del negozio dentro un riquadro chiaro, usata sulle carte colorate
class Monogram extends StatelessWidget {
  const Monogram({super.key, required this.letter, this.size = 30});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Text(letter, style: titleFont(size: size / 2, color: Colors.white)),
    );
  }
}
