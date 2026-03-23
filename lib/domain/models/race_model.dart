/// Represents items the player can collect during the race.
enum RaceItem {
  coVang,    // Cỏ vàng: +1 bonus step
  speedBoost // Speed boost: +2 bonus steps
}

extension RaceItemExtension on RaceItem {
  String get label {
    switch (this) {
      case RaceItem.coVang:
        return 'Cỏ vàng';
      case RaceItem.speedBoost:
        return 'Tăng tốc';
    }
  }

  String get emoji {
    switch (this) {
      case RaceItem.coVang:
        return '🌾';
      case RaceItem.speedBoost:
        return '⚡';
    }
  }

  int get bonusSteps {
    switch (this) {
      case RaceItem.coVang:
        return 1;
      case RaceItem.speedBoost:
        return 2;
    }
  }
}
