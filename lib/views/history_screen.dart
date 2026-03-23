import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_view_model.dart';
import '../domain/models/dice_item.dart';
import '../domain/models/bet_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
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
                    const Expanded(
                      child: Center(
                        child: Text(
                          '📜 Lịch Sử Cược',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (vm.history.isNotEmpty)
                      GestureDetector(
                        onTap: () => _showClearDialog(context, vm),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white, size: 20),
                        ),
                      )
                    else
                      const SizedBox(width: 36),
                  ],
                ),
              ),

              // Stats summary
              if (vm.history.isNotEmpty) _buildStats(vm),

              // History list
              Expanded(
                child: vm.history.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🐎', style: TextStyle(fontSize: 60)),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có lịch sử cược',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Hãy bắt đầu chơi nào!',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: vm.history.length,
                        itemBuilder: (context, index) {
                          return _buildHistoryCard(
                            vm.history[index],
                            vm.history.length - index,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats(GameViewModel vm) {
    int totalWins = 0;
    int totalLosses = 0;
    int totalBet = 0;
    int totalPayout = 0;

    for (final entry in vm.history) {
      totalBet += entry.totalBet;
      totalPayout += entry.payout;
      if (entry.netResult > 0) {
        totalWins++;
      } else if (entry.netResult < 0) {
        totalLosses++;
      }
    }

    final netTotal = totalPayout - totalBet;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Tổng ván', '${vm.history.length}', Colors.white),
          _buildStatItem('Thắng', '$totalWins', const Color(0xFF4CAF50)),
          _buildStatItem('Thua', '$totalLosses', Colors.redAccent),
          _buildStatItem(
            'Lời/Lỗ',
            '${netTotal >= 0 ? '+' : ''}${BetModel.formatMoney(netTotal.abs())} VND',
            netTotal >= 0 ? const Color(0xFF4CAF50) : Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(HistoryEntry entry, int roundNumber) {
    final isWin = entry.netResult > 0;
    final isDraw = entry.netResult == 0;
    final timeStr =
        '${entry.time.hour.toString().padLeft(2, '0')}:${entry.time.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWin
              ? const Color(0xFF4CAF50).withOpacity(0.5)
              : isDraw
                  ? Colors.white24
                  : Colors.redAccent.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isWin
                      ? const Color(0xFF4CAF50).withOpacity(0.3)
                      : isDraw
                          ? Colors.grey.withOpacity(0.3)
                          : Colors.redAccent.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Ván #$roundNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Combo badge
              if (entry.comboLabel != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: entry.comboLabel == 'Mã Đáo Thành Công'
                          ? [const Color(0xFFC62828), const Color(0xFFFF8F00)]
                          : [const Color(0xFF6A1B9A), const Color(0xFFE91E63)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    '🐎 ${entry.comboLabel!}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                timeStr,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Dice results
          Row(
            children: [
              const Text(
                'Kết quả: ',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              ...entry.result.map((d) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: d.hasImage
                        ? Image.asset(d.imagePath!, width: 22, height: 22, fit: BoxFit.contain)
                        : Text(d.emoji, style: const TextStyle(fontSize: 22)),
                  )),
            ],
          ),

          const SizedBox(height: 8),

          // Bets placed
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: entry.bets.entries.map((bet) {
              final matched =
                  entry.result.where((d) => d == bet.key).length;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: matched > 0
                      ? const Color(0xFF4CAF50).withOpacity(0.3)
                      : Colors.redAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (bet.key.hasImage)
                      Image.asset(bet.key.imagePath!, width: 14, height: 14, fit: BoxFit.contain)
                    else
                      Text(bet.key.emoji, style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 3),
                    Text(
                      '${BetModel.formatChip(bet.value)}${matched > 0 ? ' ×$matched' : ''}',
                      style: TextStyle(
                        color: matched > 0
                            ? const Color(0xFF81C784)
                            : Colors.redAccent.shade100,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),

          // Payout row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cược: ${BetModel.formatMoney(entry.totalBet)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
              Text(
                'Thưởng: ${BetModel.formatMoney(entry.payout)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
              Text(
                entry.netResult >= 0
                    ? '+${BetModel.formatMoney(entry.netResult)}'
                    : '-${BetModel.formatMoney(-entry.netResult)}',
                style: TextStyle(
                  color: isWin
                      ? const Color(0xFF4CAF50)
                      : isDraw
                          ? Colors.white54
                          : Colors.redAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, GameViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa lịch sử?'),
        content: const Text('Tất cả lịch sử cược sẽ bị xóa. Bạn có chắc?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              vm.clearHistory();
              Navigator.pop(ctx);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
