enum DiceType { ngua, lixi, banhchung, comayman, phaohoa, vang }

extension DiceTypeExtension on DiceType {
  String get label {
    switch (this) {
      case DiceType.ngua:
        return 'Ngựa';
      case DiceType.lixi:
        return 'Lì xì';
      case DiceType.banhchung:
        return 'Bánh chưng';
      case DiceType.comayman:
        return 'Cỏ may mắn';
      case DiceType.phaohoa:
        return 'Pháo hoa';
      case DiceType.vang:
        return 'Vàng';
    }
  }

  String get emoji {
    switch (this) {
      case DiceType.ngua:
        return '🐎';
      case DiceType.lixi:
        return '🧧';
      case DiceType.banhchung:
        return '🟩';
      case DiceType.comayman:
        return '🍀';
      case DiceType.phaohoa:
        return '🎇';
      case DiceType.vang:
        return '🥇';
    }
  }

  /// Returns asset image path for types that use images instead of emoji.
  /// Returns null if this type uses an emoji.
  String? get imagePath {
    switch (this) {
      case DiceType.banhchung:
        return 'assets/images/banh_chung.png';
      case DiceType.vang:
        return 'assets/images/vang.png';
      default:
        return null;
    }
  }

  /// Whether this dice type uses an image asset instead of emoji.
  bool get hasImage => imagePath != null;
}

class HistoryEntry {
  final List<DiceType> result;
  final Map<DiceType, int> bets;
  final int totalBet;
  final int payout;
  final int netResult;
  final DateTime time;
  final String? comboLabel;

  HistoryEntry({
    required this.result,
    required this.bets,
    required this.totalBet,
    required this.payout,
    required this.netResult,
    required this.time,
    this.comboLabel,
  });
}