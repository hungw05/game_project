import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../domain/models/dice_item.dart';
import '../domain/models/bet_model.dart';
import '../domain/models/player_model.dart';
import '../viewmodels/multiplayer_view_model.dart';
import 'widgets/dice_widget.dart';
import 'widgets/chip_selector.dart';
import 'widgets/betting_cell.dart';
import 'multiplayer_result_screen.dart';

class MultiplayerGameScreen extends StatelessWidget {
  final List<Player> players;

  const MultiplayerGameScreen({super.key, required this.players});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final vm = MultiplayerViewModel();
        vm.initGame(players);
        return vm;
      },
      child: const _MultiplayerGameBody(),
    );
  }
}

class _MultiplayerGameBody extends StatelessWidget {
  const _MultiplayerGameBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MultiplayerViewModel>();

    // Navigate to result screen when finished
    if (vm.phase == MultiplayerPhase.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MultiplayerResultScreen(
              players: vm.rankedPlayers,
              roundsPlayed: vm.roundNumber,
            ),
          ),
        );
      });
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8B0000),
              Color(0xFFB22222),
              Color(0xFFCD5C5C),
              Color(0xFFB22222),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              _buildTopBar(context, vm),

              const SizedBox(height: 4),

              // Player indicator bar
              _buildPlayerBar(vm),

              const SizedBox(height: 4),

              // Phase-specific content
              if (vm.phase == MultiplayerPhase.betting ||
                  vm.phase == MultiplayerPhase.rolling)
                ..._buildBettingPhase(context, vm),

              if (vm.phase == MultiplayerPhase.result)
                ..._buildResultPhase(context, vm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, MultiplayerViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => _showExitDialog(context, vm),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
            ),
          ),

          const Spacer(),

          // Round number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFFD700), width: 1.5),
            ),
            child: Text(
              '🏁 Ván ${vm.roundNumber}',
              style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Spacer(),

          // End game button
          GestureDetector(
            onTap: () => _showEndGameDialog(context, vm),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.flag_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerBar(MultiplayerViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: vm.players.asMap().entries.map((entry) {
          final index = entry.key;
          final player = entry.value;
          final isCurrent = index == vm.currentPlayerIndex &&
              vm.phase == MultiplayerPhase.betting;
          final isConfirmed = vm.phase != MultiplayerPhase.betting ||
              vm.players.indexOf(player) < vm.players.length &&
                  _isPlayerConfirmed(vm, player);

          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: isCurrent
                    ? player.color.withOpacity(0.4)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isCurrent
                    ? Border.all(color: player.color, width: 2)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Player.playerEmojis[index],
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (isConfirmed && vm.phase == MultiplayerPhase.betting)
                        const Text(' 🔒', style: TextStyle(fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    player.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCurrent ? Colors.white : Colors.white60,
                      fontSize: 10,
                      fontWeight:
                          isCurrent ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Text(
                    BetModel.formatChip(player.balance),
                    style: TextStyle(
                      color: const Color(0xFFFFD700).withOpacity(
                          isCurrent ? 1.0 : 0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  bool _isPlayerConfirmed(MultiplayerViewModel vm, Player player) {
    // A player is "confirmed" if they are before the current player in the list
    // or if they are the current player and have confirmed.
    return (vm.isCurrentPlayerConfirmed &&
        vm.currentPlayer.id == player.id) ||
        vm.players.indexOf(player) <
            vm.players.indexOf(vm.currentPlayer);
  }

  List<Widget> _buildBettingPhase(
      BuildContext context, MultiplayerViewModel vm) {
    final player = vm.currentPlayer;

    return [
      const SizedBox(height: 4),

      // Current player banner
      if (vm.phase == MultiplayerPhase.betting && !vm.isCurrentPlayerConfirmed)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                player.color.withOpacity(0.8),
                player.color,
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: player.color.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                Player.playerEmojis[vm.currentPlayerIndex],
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 10),
              Text(
                '${player.name} — Đặt cược!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

      if (vm.phase == MultiplayerPhase.betting && vm.isCurrentPlayerConfirmed)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.green.withOpacity(0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${player.name} đã đặt xong!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

      const SizedBox(height: 4),

      // Chip selector
      if (!vm.isCurrentPlayerConfirmed)
        ChipSelector(
          selectedChip: vm.selectedChip,
          balance: player.balance,
          totalBet: vm.currentPlayerTotalBet,
          onChipSelected: vm.selectChip,
        ),

      const SizedBox(height: 6),

      // Dice area
      Expanded(
        flex: 4,
        child: _buildDiceArea(vm),
      ),

      // Balance bar
      _buildBalanceBar(vm),

      const SizedBox(height: 6),

      // Betting board
      if (!vm.isCurrentPlayerConfirmed)
        Expanded(
          flex: 5,
          child: _buildBettingBoard(vm),
        ),

      if (vm.isCurrentPlayerConfirmed)
        Expanded(
          flex: 5,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⏳', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  vm.allPlayersConfirmed
                      ? 'Tất cả đã đặt xong!\nNhấn LẮC để bắt đầu!'
                      : 'Đang chờ người chơi khác...\nChuyền máy cho người tiếp theo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),

      const SizedBox(height: 6),

      // Action buttons
      _buildActionButtons(context, vm),

      const SizedBox(height: 10),
    ];
  }

  Widget _buildDiceArea(MultiplayerViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Center(
        child: vm.phase == MultiplayerPhase.betting && !vm.currentPlayerHasBets && !vm.isCurrentPlayerConfirmed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🐎', style: TextStyle(fontSize: 60)),
                  const SizedBox(height: 8),
                  Text(
                    'Đặt cược rồi nhấn Xong!',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: vm.currentResult.map((dice) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: DiceWidget(
                        key: ValueKey(
                            '${dice.name}_${DateTime.now().millisecondsSinceEpoch}'),
                        type: dice,
                        isRolling: vm.isRolling,
                        size: 80,
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }

  Widget _buildBalanceBar(MultiplayerViewModel vm) {
    final player = vm.currentPlayer;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '💰 ${BetModel.formatMoney(player.balance)} VND',
              style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Cược: ${BetModel.formatMoney(vm.currentPlayerTotalBet)} VND',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBettingBoard(MultiplayerViewModel vm) {
    final types = DiceType.values;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5DEB3).withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFDAA520),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: types.length,
          itemBuilder: (context, index) {
            final type = types[index];
            return BettingCell(
              type: type,
              betAmount: vm.currentPlayerBets[type] ?? 0,
              isResult: false,
              matchCount: 0,
              onTap: () {
                if (vm.phase == MultiplayerPhase.betting &&
                    !vm.isCurrentPlayerConfirmed) {
                  vm.placeBet(type);
                }
              },
              onLongPress: () {
                if (vm.phase == MultiplayerPhase.betting &&
                    !vm.isCurrentPlayerConfirmed) {
                  vm.removeBet(type);
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, MultiplayerViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          // Clear / secondary button
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: () {
                if (vm.phase == MultiplayerPhase.betting &&
                    !vm.isCurrentPlayerConfirmed &&
                    vm.currentPlayerHasBets) {
                  vm.clearCurrentPlayerBets();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: vm.currentPlayerHasBets && !vm.isCurrentPlayerConfirmed
                      ? Colors.grey.shade700
                      : Colors.grey.shade800.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'Xóa cược',
                    style: TextStyle(
                      color: vm.currentPlayerHasBets &&
                              !vm.isCurrentPlayerConfirmed
                          ? Colors.white
                          : Colors.white38,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Main action button
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: () {
                if (vm.phase == MultiplayerPhase.rolling) return;

                if (vm.allPlayersConfirmed) {
                  // All confirmed → roll
                  vm.rollDice();
                } else if (vm.isCurrentPlayerConfirmed) {
                  // Current confirmed → go to next
                  vm.goToNextPlayer();
                } else if (vm.currentPlayerHasBets) {
                  // Has bets → confirm
                  vm.confirmBet();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: _getMainButtonGradient(vm),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: _getMainButtonEnabled(vm)
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    _getMainButtonLabel(vm),
                    style: TextStyle(
                      color: _getMainButtonEnabled(vm)
                          ? const Color(0xFF8B0000)
                          : Colors.white38,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMainButtonLabel(MultiplayerViewModel vm) {
    if (vm.isRolling) return '🐎 Đang lắc...';
    if (vm.allPlayersConfirmed) return '🐎 LẮC XÚC XẮC!';
    if (vm.isCurrentPlayerConfirmed) return '👉 Chuyển lượt';
    if (vm.currentPlayerHasBets) return '👌 Xong lượt';
    return '👌 Xong lượt';
  }

  bool _getMainButtonEnabled(MultiplayerViewModel vm) {
    if (vm.isRolling) return false;
    if (vm.allPlayersConfirmed) return true;
    if (vm.isCurrentPlayerConfirmed) return true;
    return vm.currentPlayerHasBets;
  }

  LinearGradient _getMainButtonGradient(MultiplayerViewModel vm) {
    if (_getMainButtonEnabled(vm)) {
      if (vm.allPlayersConfirmed) {
        return const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
        );
      }
      if (vm.isCurrentPlayerConfirmed) {
        return LinearGradient(
          colors: [
            vm.currentPlayer.color,
            vm.currentPlayer.color.withOpacity(0.7),
          ],
        );
      }
      return const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
      );
    }
    return LinearGradient(
      colors: [Colors.grey.shade600, Colors.grey.shade700],
    );
  }

  // Round result phase
  List<Widget> _buildResultPhase(
      BuildContext context, MultiplayerViewModel vm) {
    return [
      const SizedBox(height: 8),

      // Dice result
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFFD700).withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            const Text(
              '🎲 Kết quả lắc',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: vm.currentResult.map((dice) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: DiceWidget(type: dice, isRolling: false, size: 70),
                );
              }).toList(),
            ),
            if (vm.roundResults.any((r) => r.comboLabel != null)) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC62828), Color(0xFFFF8F00)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '🐎 ${vm.roundResults.firstWhere((r) => r.comboLabel != null).comboLabel}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),

      const SizedBox(height: 12),

      // Results for each player
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: vm.roundResults.length,
          itemBuilder: (_, index) {
            final result = vm.roundResults[index];
            return _buildPlayerResultCard(result, index, vm.currentResult);
          },
        ),
      ),

      const SizedBox(height: 8),

      // Next round button
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => vm.endGame(),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      'Kết thúc',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () => vm.nextRound(),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      '🎲 Ván tiếp theo',
                      style: TextStyle(
                        color: Color(0xFF8B0000),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 10),
    ];
  }

  Widget _buildPlayerResultCard(MultiplayerRoundResult result, int index, List<DiceType> diceResult) {
    final isWin = result.netResult > 0;
    final isDraw = result.netResult == 0;
    final player = result.player;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWin
              ? const Color(0xFF4CAF50).withOpacity(0.6)
              : isDraw
                  ? Colors.white24
                  : Colors.redAccent.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Player info row
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: player.color.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: player.color),
                ),
                child: Center(
                  child: Text(Player.playerEmojis[player.id],
                      style: const TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                player.name,
                style: TextStyle(
                  color: player.color,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                result.netResult >= 0
                    ? '+${BetModel.formatMoney(result.netResult)}'
                    : '-${BetModel.formatMoney(-result.netResult)}',
                style: TextStyle(
                  color: isWin
                      ? const Color(0xFF40E344)
                      : isDraw
                          ? Colors.blueAccent
                          : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isWin ? '🏆' : isDraw ? '😐' : '😢',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Bet details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Bets placed
              Wrap(
                spacing: 6,
                children: result.bets.entries.map((bet) {
                  final matched = result.totalBet > 0
                      ? _countMatches(bet.key, diceResult)
                      : 0;

                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: matched > 0
                          ? const Color(0xFF4CAF50).withOpacity(0.3)
                          : Colors.redAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (bet.key.hasImage)
                          Image.asset(bet.key.imagePath!,
                              width: 14, height: 14, fit: BoxFit.contain)
                        else
                          Text(bet.key.emoji,
                              style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 3),
                        Text(
                          BetModel.formatChip(bet.value),
                          style: TextStyle(
                            color: matched > 0
                                ? const Color(0xFF81C784)
                                : Colors.redAccent.shade100,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              // Balance after
              Text(
                'Số dư: ${BetModel.formatChip(player.balance)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _countMatches(DiceType type, List<DiceType> result) {
    return result.where((d) => d == type).length;
  }

  void _showExitDialog(BuildContext context, MultiplayerViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Thoát?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Bạn có muốn thoát? Dữ liệu game sẽ bị mất.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Thoát', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEndGameDialog(BuildContext context, MultiplayerViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Kết thúc game?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Kết thúc và xem bảng xếp hạng?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tiếp tục chơi'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              vm.endGame();
            },
            child:
                const Text('Kết thúc', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }
}
