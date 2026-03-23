import 'package:flutter/material.dart';
import '../../domain/models/dice_item.dart';
import '../../domain/models/bet_model.dart';

class BettingCell extends StatelessWidget {
  final DiceType type;
  final int betAmount;
  final bool isResult;
  final int matchCount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const BettingCell({
    super.key,
    required this.type,
    required this.betAmount,
    this.isResult = false,
    this.matchCount = 0,
    required this.onTap,
    required this.onLongPress,
  });

  Color _getCellColor(DiceType type) {
    switch (type) {
      case DiceType.ngua:
        return const Color(0xFFC62828);       // bold red
      case DiceType.lixi:
        return const Color(0xFFE65100);       // orange
      case DiceType.banhchung:
        return const Color(0xFFFF8F00);       // amber
      case DiceType.comayman:
        return const Color(0xFF2E7D32);       // green
      case DiceType.phaohoa:
        return const Color(0xFF6A1B9A);       // purple
      case DiceType.vang:
        return const Color(0xFFF9A825);       // gold
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCellColor(type);
    final hasWon = isResult && matchCount > 0;
    final hasLost = isResult && matchCount == 0 && betAmount > 0;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: hasWon
                ? [const Color(0xFFFFD700), const Color(0xFFFFA000)]
                : hasLost
                    ? [Colors.grey.shade400, Colors.grey.shade600]
                    : [
                        color.withOpacity(0.15),
                        color.withOpacity(0.05),
                      ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: betAmount > 0 ? color : color.withOpacity(0.3),
            width: betAmount > 0 ? 3 : 1.5,
          ),
          boxShadow: hasWon
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.5),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : betAmount > 0
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            type.hasImage
                ? Image.asset(
                    type.imagePath!,
                    width: hasWon ? 36 : 32,
                    height: hasWon ? 36 : 32,
                    fit: BoxFit.contain,
                  )
                : Text(
                    type.emoji,
                    style: TextStyle(
                      fontSize: hasWon ? 36 : 32,
                    ),
                  ),
            const SizedBox(height: 4),
            Text(
              type.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: hasWon
                    ? Colors.white
                    : hasLost
                        ? Colors.white70
                        : color,
              ),
            ),
            if (betAmount > 0) ...[
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: hasWon
                      ? Colors.green
                      : color.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  BetModel.formatChip(betAmount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            if (hasWon) ...[
              const SizedBox(height: 2),
              Text(
                'x$matchCount 🎉',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
