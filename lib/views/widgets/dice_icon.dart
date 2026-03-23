import 'package:flutter/material.dart';
import '../../domain/models/dice_item.dart';

/// A widget that displays a dice type's icon as either an image asset or emoji.
class DiceIcon extends StatelessWidget {
  final DiceType type;
  final double size;

  const DiceIcon({
    super.key,
    required this.type,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    if (type.hasImage) {
      return Image.asset(
        type.imagePath!,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }
    return Text(
      type.emoji,
      style: TextStyle(fontSize: size * 0.85),
    );
  }
}
