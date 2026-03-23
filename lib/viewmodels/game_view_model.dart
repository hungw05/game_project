import 'dart:math';
import 'package:flutter/material.dart';
import '../domain/models/dice_item.dart';
import '../domain/models/bet_model.dart';
import '../domain/models/race_model.dart';

enum GameState { idle, betting, rolling, result }

class GameViewModel extends ChangeNotifier {
  List<DiceType> _currentResult = [DiceType.ngua, DiceType.ngua, DiceType.ngua];
  final List<HistoryEntry> _history = [];
  GameState _gameState = GameState.idle;
  int _balance = 200000;
  int _selectedChip = BetModel.chipValues[0]; // 10K default
  final Map<DiceType, int> _currentBets = {};

  // Combo
  String? _lastCombo;

  // Race state
  int _racePosition = 0;
  final int _raceTrackLength = 10;
  bool _raceFinished = false;
  bool _raceRewardClaimed = false;
  final List<RaceItem> _inventory = [];
  bool _boostActiveNextRound = false;

  // Check-in state
  DateTime? _lastCheckInDate;
  int _checkInStreak = 0;
  String? _lastCheckInRewardMessage;

  // Getters
  List<DiceType> get currentResult => _currentResult;
  List<HistoryEntry> get history => _history;
  GameState get gameState => _gameState;
  bool get isRolling => _gameState == GameState.rolling;
  int get balance => _balance;
  int get selectedChip => _selectedChip;
  Map<DiceType, int> get currentBets => Map.unmodifiable(_currentBets);
  String? get lastCombo => _lastCombo;

  // Race getters
  int get racePosition => _racePosition;
  int get raceTrackLength => _raceTrackLength;
  bool get raceFinished => _raceFinished;
  bool get raceRewardClaimed => _raceRewardClaimed;
  List<RaceItem> get inventory => List.unmodifiable(_inventory);
  bool get boostActiveNextRound => _boostActiveNextRound;

  // Check-in getters
  int get checkInStreak => _checkInStreak;
  String? get lastCheckInRewardMessage => _lastCheckInRewardMessage;
  bool get canCheckIn {
    if (_lastCheckInDate == null) return true;
    final now = DateTime.now();
    return now.year != _lastCheckInDate!.year ||
        now.month != _lastCheckInDate!.month ||
        now.day != _lastCheckInDate!.day;
  }

  // Check-in method
  void checkIn() {
    if (!canCheckIn) return;

    // Check if streak should continue or reset
    if (_lastCheckInDate != null) {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final isConsecutive = yesterday.year == _lastCheckInDate!.year &&
          yesterday.month == _lastCheckInDate!.month &&
          yesterday.day == _lastCheckInDate!.day;
      if (!isConsecutive) {
        _checkInStreak = 0; // Reset streak if not consecutive
      }
    }

    _checkInStreak++;
    _lastCheckInDate = DateTime.now();

    // Distribute rewards based on streak
    int bonusMoney = 0;
    List<String> rewardParts = [];

    if (_checkInStreak <= 2) {
      bonusMoney = 10000;
      rewardParts.add('+10,000 VND');
    } else if (_checkInStreak <= 4) {
      bonusMoney = 10000;
      _inventory.add(RaceItem.coVang);
      rewardParts.add('+10,000 VND');
      rewardParts.add('+1 Cỏ vàng 🌾');
    } else if (_checkInStreak <= 6) {
      bonusMoney = 20000;
      _inventory.add(RaceItem.speedBoost);
      rewardParts.add('+20,000 VND');
      rewardParts.add('+1 Tăng tốc ⚡');
    } else {
      // Day 7 - big reward, reset streak
      bonusMoney = 50000;
      _inventory.add(RaceItem.coVang);
      _inventory.add(RaceItem.speedBoost);
      rewardParts.add('+50,000 VND');
      rewardParts.add('+1 Cỏ vàng 🌾');
      rewardParts.add('+1 Tăng tốc ⚡');
      _checkInStreak = 0; // Reset after day 7
    }

    _balance += bonusMoney;
    _lastCheckInRewardMessage = 'Ngày ${_checkInStreak == 0 ? 7 : _checkInStreak}: ${rewardParts.join(', ')}';

    notifyListeners();
  }

  void clearCheckInRewardMessage() {
    _lastCheckInRewardMessage = null;
    notifyListeners();
  }

  int get totalCurrentBet {
    int total = 0;
    _currentBets.forEach((_, value) => total += value);
    return total;
  }

  bool get hasBets => _currentBets.isNotEmpty && totalCurrentBet > 0;

  // Select chip denomination
  void selectChip(int chipValue) {
    _selectedChip = chipValue;
    notifyListeners();
  }

  // Place a bet on a symbol
  void placeBet(DiceType type) {
    if (_gameState == GameState.rolling) return;
    if (_selectedChip > _balance - totalCurrentBet) return;

    _gameState = GameState.betting;
    _currentBets[type] = (_currentBets[type] ?? 0) + _selectedChip;
    notifyListeners();
  }

  // Remove bet from a symbol
  void removeBet(DiceType type) {
    if (_gameState == GameState.rolling) return;
    if (!_currentBets.containsKey(type)) return;

    final current = _currentBets[type]!;
    if (current <= _selectedChip) {
      _currentBets.remove(type);
    } else {
      _currentBets[type] = current - _selectedChip;
    }
    if (_currentBets.isEmpty) {
      _gameState = GameState.idle;
    }
    notifyListeners();
  }

  // Clear all bets
  void clearBets() {
    if (_gameState == GameState.rolling) return;
    _currentBets.clear();
    _gameState = GameState.idle;
    notifyListeners();
  }

  // Use a race item (activate boost for next round)
  void useItem(RaceItem item) {
    if (!_inventory.contains(item)) return;
    _inventory.remove(item);
    _boostActiveNextRound = true;
    notifyListeners();
  }

  // Check for special combos
  String? _detectCombo(List<DiceType> result) {
    final nguaCount = result.where((d) => d == DiceType.ngua).length;
    final phaohoaCount = result.where((d) => d == DiceType.phaohoa).length;

    if (nguaCount == 3) {
      return 'Mã Đáo Thành Công';
    }
    if (nguaCount == 2 && phaohoaCount == 1) {
      return 'Combo Tết';
    }
    return null;
  }

  // Roll the dice!
  Future<void> rollDice() async {
    if (!hasBets) return;
    if (_gameState == GameState.rolling) return;

    // Deduct total bet from balance
    final totalBet = totalCurrentBet;
    _balance -= totalBet;

    _gameState = GameState.rolling;
    _lastCombo = null;
    notifyListeners();

    // Simulate rolling animation for 2 seconds
    final random = Random();

    // Quick random changes during animation
    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      _currentResult = List.generate(3, (_) {
        return DiceType.values[random.nextInt(DiceType.values.length)];
      });
      notifyListeners();
    }

    // Final result
    _currentResult = List.generate(3, (_) {
      return DiceType.values[random.nextInt(DiceType.values.length)];
    });

    // Detect combo
    final combo = _detectCombo(_currentResult);
    _lastCombo = combo;

    // Calculate payout
    int payout = 0;

    if (combo == 'Mã Đáo Thành Công') {
      // 3 ngựa → x6 tất cả tiền cược vào ngựa
      final nguaBet = _currentBets[DiceType.ngua] ?? 0;
      if (nguaBet > 0) {
        payout += nguaBet * 6;
      }
      // Normal payout for other bets
      for (final bet in _currentBets.entries) {
        if (bet.key == DiceType.ngua) continue;
        final matchCount =
            _currentResult.where((d) => d == bet.key).length;
        if (matchCount > 0) {
          payout += bet.value + (matchCount * bet.value);
        }
      }
    } else {
      // Normal payout calculation
      for (final bet in _currentBets.entries) {
        final matchCount =
            _currentResult.where((d) => d == bet.key).length;
        if (matchCount > 0) {
          payout += bet.value + (matchCount * bet.value);
        }
      }
      // Combo Tết: bonus 50% of total payout
      if (combo == 'Combo Tết') {
        payout = (payout * 1.5).round();
      }
    }

    _balance += payout;

    // Advance race if player won
    final netResult = payout - totalBet;
    if (netResult > 0 && !_raceFinished) {
      int steps = 1;
      if (_boostActiveNextRound) {
        steps += 2;
        _boostActiveNextRound = false;
      }
      _racePosition = (_racePosition + steps).clamp(0, _raceTrackLength);

      // Check race finish
      if (_racePosition >= _raceTrackLength && !_raceRewardClaimed) {
        _raceFinished = true;
        _raceRewardClaimed = true;
        _balance += 100000; // Lì xì lớn!
      }

      // Random chance to get item (30% on win)
      if (!_raceFinished && random.nextDouble() < 0.3) {
        final item = random.nextBool() ? RaceItem.coVang : RaceItem.speedBoost;
        _inventory.add(item);
      }
    }

    // Save history
    _history.insert(
      0,
      HistoryEntry(
        result: List.from(_currentResult),
        bets: Map.from(_currentBets),
        totalBet: totalBet,
        payout: payout,
        netResult: netResult,
        time: DateTime.now(),
        comboLabel: combo,
      ),
    );

    _gameState = GameState.result;
    notifyListeners();

    // Auto-reset to idle after showing result
    await Future.delayed(const Duration(seconds: 2));
    _currentBets.clear();
    _gameState = GameState.idle;
    notifyListeners();
  }

  // Reset game
  void resetGame() {
    _balance = 200000;
    _currentBets.clear();
    _history.clear();
    _lastCombo = null;
    _gameState = GameState.idle;
    resetRace();
    notifyListeners();
  }

  // Reset race only
  void resetRace() {
    _racePosition = 0;
    _raceFinished = false;
    _raceRewardClaimed = false;
    _inventory.clear();
    _boostActiveNextRound = false;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}