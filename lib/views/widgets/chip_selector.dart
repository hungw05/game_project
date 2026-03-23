import 'package:flutter/material.dart';
import '../../domain/models/bet_model.dart';

class ChipSelector extends StatelessWidget {
  final int selectedChip;
  final int balance;
  final int totalBet;
  final ValueChanged<int> onChipSelected;

  const ChipSelector({
    super.key,
    required this.selectedChip,
    required this.balance,
    required this.totalBet,
    required this.onChipSelected,
  });

  static const List<Color> chipColors = [
    Color(0xFF8B5CF6), // 10K - purple
    Color(0xFF10B981), // 20K - green
    Color(0xFF6366F1), // 50K - indigo
    Color(0xFF14B8A6), // 100K - teal
    Color(0xFFEC4899), // 200K - pink
    Color(0xFFF59E0B), // 500K - gold
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(BetModel.chipValues.length, (index) {
          final chip = BetModel.chipValues[index];
          final isSelected = selectedChip == chip;
          final canAfford = chip <= (balance - totalBet);

          return GestureDetector(
            onTap: canAfford ? () => onChipSelected(chip) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 52 : 46,
              height: isSelected ? 52 : 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: canAfford
                    ? chipColors[index]
                    : chipColors[index].withOpacity(0.3),
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.white54,
                  width: isSelected ? 3 : 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: chipColors[index].withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Center(
                child: Text(
                  BetModel.formatChip(chip),
                  style: TextStyle(
                    color: canAfford ? Colors.white : Colors.white60,
                    fontSize: isSelected ? 12 : 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
