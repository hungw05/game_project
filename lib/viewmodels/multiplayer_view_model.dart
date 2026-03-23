import 'dart:math';
import 'package:flutter/material.dart';
import '../domain/models/dice_item.dart';
import '../domain/models/player_model.dart';

enum MultiplayerPhase { betting, rolling, result, finished }

class MultiplayerRoundResult {
  final Player player;
  final Map<DiceType, int> bets;
  final int totalBet;
  final int payout;
  final int netResult;
  final String? comboLabel;

  MultiplayerRoundResult({
    required this.player,
    required this.bets,
    required this.totalBet,
    required this.payout,
    required this.netResult,
    this.comboLabel,
  });
}

class MultiplayerViewModel extends ChangeNotifier {
  List<Player> _players = [];
  int _currentPlayerIndex = 0;
  int _roundNumber = 1;
  MultiplayerPhase _phase = MultiplayerPhase.betting;
  List<DiceType> _currentResult = [DiceType.ngua, DiceType.ngua, DiceType.ngua];
  int _selectedChip = 10000;

  // Each player's bets for the current round
  final Map<int, Map<DiceType, int>> _playerBets = {};

  // Track which players have confirmed their bets this round
  final Set<int> _confirmedPlayers = {};

  // Round results after rolling
  List<MultiplayerRoundResult> _roundResults = [];

  // Getters
  List<Player> get players => List.unmodifiable(_players);
  int get currentPlayerIndex => _currentPlayerIndex;
  Player get currentPlayer => _players[_currentPlayerIndex];
  int get roundNumber => _roundNumber;
  MultiplayerPhase get phase => _phase;
  List<DiceType> get currentResult => _currentResult;
  int get selectedChip => _selectedChip;
  List<MultiplayerRoundResult> get roundResults => List.unmodifiable(_roundResults);
  bool get isRolling => _phase == MultiplayerPhase.rolling;

  Map<DiceType, int> get currentPlayerBets {
    return Map.unmodifiable(_playerBets[currentPlayer.id] ?? {});
  }

  int get currentPlayerTotalBet {
    final bets = _playerBets[currentPlayer.id];
    if (bets == null) return 0;
    int total = 0;
    bets.forEach((_, value) => total += value);
    return total;
  }

  bool get currentPlayerHasBets => currentPlayerTotalBet > 0;

  bool get allPlayersConfirmed =>
      _confirmedPlayers.length == _players.length;

  bool get isCurrentPlayerConfirmed =>
      _confirmedPlayers.contains(currentPlayer.id);

  // Initialize game with players
  void initGame(List<Player> players) {
    _players = players;
    _currentPlayerIndex = 0;
    _roundNumber = 1;
    _phase = MultiplayerPhase.betting;
    _playerBets.clear();
    _confirmedPlayers.clear();
    _roundResults.clear();
    _currentResult = [DiceType.ngua, DiceType.ngua, DiceType.ngua];
    _selectedChip = 10000;
    notifyListeners();
  }

  void selectChip(int chipValue) {
    _selectedChip = chipValue;
    notifyListeners();
  }

  // Place a bet for current player
  void placeBet(DiceType type) {
    if (_phase != MultiplayerPhase.betting) return;
    if (isCurrentPlayerConfirmed) return;

    final playerId = currentPlayer.id;
    final currentTotal = currentPlayerTotalBet;
    if (_selectedChip > currentPlayer.balance - currentTotal) return;

    _playerBets.putIfAbsent(playerId, () => {});
    _playerBets[playerId]![type] =
        (_playerBets[playerId]![type] ?? 0) + _selectedChip;
    notifyListeners();
  }

  // Remove bet for current player
  void removeBet(DiceType type) {
    if (_phase != MultiplayerPhase.betting) return;
    if (isCurrentPlayerConfirmed) return;

    final playerId = currentPlayer.id;
    final bets = _playerBets[playerId];
    if (bets == null || !bets.containsKey(type)) return;

    final current = bets[type]!;
    if (current <= _selectedChip) {
      bets.remove(type);
    } else {
      bets[type] = current - _selectedChip;
    }
    if (bets.isEmpty) {
      _playerBets.remove(playerId);
    }
    notifyListeners();
  }

  // Clear all bets for current player
  void clearCurrentPlayerBets() {
    if (_phase != MultiplayerPhase.betting) return;
    if (isCurrentPlayerConfirmed) return;

    _playerBets.remove(currentPlayer.id);
    notifyListeners();
  }

  // Confirm current player's bet and move to next
  void confirmBet() {
    if (_phase != MultiplayerPhase.betting) return;
    if (!currentPlayerHasBets) return;

    _confirmedPlayers.add(currentPlayer.id);
    notifyListeners();
  }

  // Navigate to next player (used after confirming)
  void goToNextPlayer() {
    if (!isCurrentPlayerConfirmed) return;

    // Find next unconfirmed player
    for (int i = 1; i <= _players.length; i++) {
      final nextIndex = (_currentPlayerIndex + i) % _players.length;
      if (!_confirmedPlayers.contains(_players[nextIndex].id)) {
        _currentPlayerIndex = nextIndex;
        _selectedChip = 10000;
        notifyListeners();
        return;
      }
    }
    // All confirmed — ready to roll
    notifyListeners();
  }

  // Detect combo (reused logic from single player)
  String? _detectCombo(List<DiceType> result) {
    final nguaCount = result.where((d) => d == DiceType.ngua).length;
    final phaohoaCount = result.where((d) => d == DiceType.phaohoa).length;

    if (nguaCount == 3) return 'Mã Đáo Thành Công';
    if (nguaCount == 2 && phaohoaCount == 1) return 'Combo Tết';
    return null;
  }

  // Roll dice for all players
  Future<void> rollDice() async {
    if (!allPlayersConfirmed) return;
    if (_phase == MultiplayerPhase.rolling) return;

    // Deduct bets from balances
    for (final player in _players) {
      final bets = _playerBets[player.id];
      if (bets != null) {
        int totalBet = 0;
        bets.forEach((_, value) => totalBet += value);
        player.balance -= totalBet;
      }
    }

    _phase = MultiplayerPhase.rolling;
    notifyListeners();

    // Rolling animation
    final random = Random();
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

    final combo = _detectCombo(_currentResult);

    // Calculate payouts for each player
    _roundResults = [];
    for (final player in _players) {
      final bets = _playerBets[player.id] ?? {};
      int totalBet = 0;
      bets.forEach((_, value) => totalBet += value);

      int payout = 0;
      String? playerCombo = combo;

      if (combo == 'Mã Đáo Thành Công') {
        final nguaBet = bets[DiceType.ngua] ?? 0;
        if (nguaBet > 0) {
          payout += nguaBet * 6;
        }
        for (final bet in bets.entries) {
          if (bet.key == DiceType.ngua) continue;
          final matchCount =
              _currentResult.where((d) => d == bet.key).length;
          if (matchCount > 0) {
            payout += bet.value + (matchCount * bet.value);
          }
        }
      } else {
        for (final bet in bets.entries) {
          final matchCount =
              _currentResult.where((d) => d == bet.key).length;
          if (matchCount > 0) {
            payout += bet.value + (matchCount * bet.value);
          }
        }
        if (combo == 'Combo Tết') {
          payout = (payout * 1.5).round();
        }
      }

      player.balance += payout;

      _roundResults.add(MultiplayerRoundResult(
        player: player,
        bets: Map.from(bets),
        totalBet: totalBet,
        payout: payout,
        netResult: payout - totalBet,
        comboLabel: totalBet > 0 ? playerCombo : null,
      ));
    }

    _phase = MultiplayerPhase.result;
    notifyListeners();
  }

  // Check if any player is bankrupt
  bool get hasPlayerBankrupt =>
      _players.any((p) => p.balance <= 0);

  List<Player> get bankruptPlayers =>
      _players.where((p) => p.balance <= 0).toList();

  // Get players sorted by balance (for scoreboard)
  List<Player> get rankedPlayers {
    final sorted = List<Player>.from(_players);
    sorted.sort((a, b) => b.balance.compareTo(a.balance));
    return sorted;
  }

  // Start next round
  void nextRound() {
    // Check for bankrupt players
    if (hasPlayerBankrupt) {
      _phase = MultiplayerPhase.finished;
      notifyListeners();
      return;
    }

    _roundNumber++;
    _currentPlayerIndex = 0;
    _phase = MultiplayerPhase.betting;
    _playerBets.clear();
    _confirmedPlayers.clear();
    _roundResults.clear();
    _selectedChip = 10000;
    notifyListeners();
  }

  // End game manually
  void endGame() {
    _phase = MultiplayerPhase.finished;
    notifyListeners();
  }
}
