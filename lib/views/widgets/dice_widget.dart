import 'package:flutter/material.dart';
import '../../domain/models/dice_item.dart';

class DiceWidget extends StatelessWidget {
  final DiceType type;
  final bool isRolling;
  final double size;

  const DiceWidget({
    super.key,
    required this.type,
    this.isRolling = false,
    this.size = 70,
  });

  Color _getDiceColor(DiceType type) {
    switch (type) {
      case DiceType.ngua:
        return const Color(0xFFC62828);
      case DiceType.lixi:
        return const Color(0xFFE65100);
      case DiceType.banhchung:
        return const Color(0xFFFF8F00);
      case DiceType.comayman:
        return const Color(0xFF2E7D32);
      case DiceType.phaohoa:
        return const Color(0xFF6A1B9A);
      case DiceType.vang:
        return const Color(0xFFF9A825);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getDiceColor(type), width: 3),
        boxShadow: [
          BoxShadow(
            color: _getDiceColor(type).withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: isRolling
            ? SizedBox(
                width: size * 0.4,
                height: size * 0.4,
                child: CircularProgressIndicator(
                  color: _getDiceColor(type),
                  strokeWidth: 3,
                ),
              )
            : type.hasImage
                ? Image.asset(
                    type.imagePath!,
                    width: size * 0.6,
                    height: size * 0.6,
                    fit: BoxFit.contain,
                  )
                : Text(
                    type.emoji,
                    style: TextStyle(fontSize: size * 0.45),
                  ),
      ),
    );
  }
}
