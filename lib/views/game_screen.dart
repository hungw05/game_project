import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_view_model.dart';
import '../domain/models/dice_item.dart';
import '../domain/models/bet_model.dart';
import '../domain/models/race_model.dart';
import 'widgets/dice_widget.dart';
import 'widgets/chip_selector.dart';
import 'widgets/betting_cell.dart';
import 'widgets/race_track_widget.dart';
import 'widgets/combo_banner.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();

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
          child: Stack(
            children: [
              Column(
                children: [
                  // Top bar: back + Balance
                  _buildTopBar(context, vm),

                  const SizedBox(height: 4),

                  // Race track
                  RaceTrackWidget(
                    position: vm.racePosition,
                    trackLength: vm.raceTrackLength,
                    finished: vm.raceFinished,
                  ),

                  const SizedBox(height: 4),

                  // Chip selector
                  ChipSelector(
                    selectedChip: vm.selectedChip,
                    balance: vm.balance,
                    totalBet: vm.totalCurrentBet,
                    onChipSelected: vm.selectChip,
                  ),

                  const SizedBox(height: 8),

                  // Dice / Bowl area
                  Expanded(
                    flex: 4,
                    child: _buildDiceArea(vm),
                  ),

                  // Balance & total bet display
                  _buildBalanceBar(vm),

                  // Items bar
                  if (vm.inventory.isNotEmpty) _buildItemsBar(vm),

                  const SizedBox(height: 6),

                  // Betting board
                  Expanded(
                    flex: 5,
                    child: _buildBettingBoard(vm),
                  ),

                  const SizedBox(height: 6),

                  // Action buttons
                  _buildActionButtons(context, vm),

                  const SizedBox(height: 10),
                ],
              ),

              // Combo banner overlay
              if (vm.gameState == GameState.result && vm.lastCombo != null)
                Positioned.fill(
                  child: Center(
                    child: ComboBanner(comboLabel: vm.lastCombo!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, GameViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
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

          // Balance
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD700), width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('💰', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Text(
                  '${BetModel.formatMoney(vm.balance)} VND',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Reset button
          GestureDetector(
            onTap: () => _showResetDialog(context, vm),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiceArea(GameViewModel vm) {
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
        child: vm.gameState == GameState.idle && !vm.hasBets
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '🐎',
                    style: TextStyle(fontSize: 60),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Đặt cược và Lắc!',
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
                        key: ValueKey('${dice.name}_${DateTime.now().millisecondsSinceEpoch}'),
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

  Widget _buildBalanceBar(GameViewModel vm) {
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
              'Tổng cược: ${BetModel.formatMoney(vm.totalCurrentBet)} VND',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
            if (vm.gameState == GameState.result) ...[
              Builder(builder: (context) {
                final lastEntry = vm.history.isNotEmpty ? vm.history.first : null;
                if (lastEntry == null) return const SizedBox.shrink();
                final net = lastEntry.netResult;
                return Text(
                  net >= 0
                      ? '+ ${BetModel.formatMoney(net)} VND '
                      : '- ${BetModel.formatMoney(-net)} VND ',
                  style: TextStyle(
                    color: net >= 0 ? const Color(0xFF4CAF50) : Colors.redAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItemsBar(GameViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          const Text(
            '🎒 Vật phẩm:',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(width: 8),
          ...vm.inventory.map((item) {
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: vm.gameState != GameState.rolling
                    ? () => vm.useItem(item)
                    : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)),
                  ),
                  child: Text(
                    '${item.emoji} ${item.label}',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
            );
          }),
          if (vm.boostActiveNextRound) ...[
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '⚡ Boost!',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBettingBoard(GameViewModel vm) {
    final types = DiceType.values;
    final resultCounts = <DiceType, int>{};
    if (vm.gameState == GameState.result) {
      for (final d in vm.currentResult) {
        resultCounts[d] = (resultCounts[d] ?? 0) + 1;
      }
    }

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
              betAmount: vm.currentBets[type] ?? 0,
              isResult: vm.gameState == GameState.result,
              matchCount: resultCounts[type] ?? 0,
              onTap: () {
                if (vm.gameState != GameState.rolling &&
                    vm.gameState != GameState.result) {
                  vm.placeBet(type);
                }
              },
              onLongPress: () {
                if (vm.gameState != GameState.rolling &&
                    vm.gameState != GameState.result) {
                  vm.removeBet(type);
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, GameViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          // Clear bets button
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: vm.hasBets && !vm.isRolling && vm.gameState != GameState.result
                  ? () => vm.clearBets()
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: vm.hasBets && !vm.isRolling
                      ? Colors.grey.shade700
                      : Colors.grey.shade800.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'Xóa cược',
                    style: TextStyle(
                      color: vm.hasBets && !vm.isRolling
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

          // Roll button
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: vm.hasBets && !vm.isRolling && vm.gameState != GameState.result
                  ? () => vm.rollDice()
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: vm.hasBets && !vm.isRolling
                      ? const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                        )
                      : LinearGradient(
                          colors: [
                            Colors.grey.shade600,
                            Colors.grey.shade700,
                          ],
                        ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: vm.hasBets && !vm.isRolling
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
                    vm.isRolling ? '🐎 Đang lắc...' : '🐎 LẮC XUÂN MÃ ĐÁO',
                    style: TextStyle(
                      color: vm.hasBets && !vm.isRolling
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

  void _showResetDialog(BuildContext context, GameViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chơi lại?'),
        content: const Text(
            'Bạn sẽ mất tất cả tiền hiện tại, đường đua sẽ reset, và bắt đầu lại với 200,000 VND. Bạn có chắc?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              vm.resetGame();
              Navigator.pop(ctx);
            },
            child: const Text('Đồng ý', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}