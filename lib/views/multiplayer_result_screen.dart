import 'package:flutter/material.dart';
import '../domain/models/player_model.dart';
import '../domain/models/bet_model.dart';

class MultiplayerResultScreen extends StatelessWidget {
  final List<Player> players; // Already sorted by balance (ranked)
  final int roundsPlayed;

  const MultiplayerResultScreen({
    super.key,
    required this.players,
    required this.roundsPlayed,
  });

  @override
  Widget build(BuildContext context) {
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
              Color(0xFFDC143C),
              Color(0xFFB22222),
              Color(0xFF8B0000),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // Trophy header
                const Text('🏆', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 10),

                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFFFFD700),
                      Color(0xFFFFF8DC),
                      Color(0xFFFFD700),
                    ],
                  ).createShader(bounds),
                  child: const Text(
                    'KẾT QUẢ',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Sau $roundsPlayed ván chơi',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 24),

                // Winner card (1st place)
                _buildWinnerCard(players[0]),

                const SizedBox(height: 16),

                // Other placements
                ...List.generate(
                  players.length - 1,
                  (i) => _buildRankCard(players[i + 1], i + 2),
                ),

                const SizedBox(height: 30),

                // Stats summary
                _buildStatsSummary(),

                const SizedBox(height: 24),

                // Back to home button
                GestureDetector(
                  onTap: () {
                    Navigator.of(context)
                        .popUntil((route) => route.isFirst);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        '🏠 Về Trang Chủ',
                        style: TextStyle(
                          color: Color(0xFF8B0000),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWinnerCard(Player player) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFD700).withOpacity(0.3),
            const Color(0xFFFFA000).withOpacity(0.2),
            const Color(0xFFFFD700).withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFFD700),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Crown + rank label
          const Text('👑', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 6),
          const Text(
            'QUÁN QUÂN',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),

          // Avatar
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: player.color.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: player.color, width: 3),
              boxShadow: [
                BoxShadow(
                  color: player.color.withOpacity(0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Center(
              child: Text(
                Player.playerEmojis[player.id],
                style: const TextStyle(fontSize: 36),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Name
          Text(
            player.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // Balance
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '💰 ${BetModel.formatMoney(player.balance)} VND',
              style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Profit/loss
          Text(
            _profitText(player),
            style: TextStyle(
              color: player.balance >= 200000
                  ? const Color(0xFF4CAF50)
                  : Colors.white.withOpacity(0.6),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankCard(Player player, int rank) {
    final isBankrupt = player.balance <= 0;
    final medals = ['', '🥇', '🥈', '🥉', '4️⃣'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBankrupt
              ? Colors.redAccent.withOpacity(0.5)
              : player.color.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: player.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                medals[rank],
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Player info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      Player.playerEmojis[player.id],
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      player.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isBankrupt) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Phá sản',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _profitText(player),
                  style: TextStyle(
                    color: player.balance >= 200000
                        ? const Color(0xFF4CAF50)
                        : Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Balance
          Text(
            '${BetModel.formatMoney(player.balance)} VND',
            style: TextStyle(
              color: isBankrupt
                  ? Colors.white.withOpacity(0.6)
                  : const Color(0xFFFFD700),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    final totalMoney = players.fold(0, (sum, p) => sum + p.balance);
    final bestPlayer = players.first;
    final worstPlayer = players.last;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Thống kê',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildStatRow('Tổng số ván', '$roundsPlayed'),
          _buildStatRow('Tổng tiền trên bàn',
              '${BetModel.formatMoney(totalMoney)} VND'),
          _buildStatRow(
              'Giàu nhất',
              '${bestPlayer.name} (${BetModel.formatMoney(bestPlayer.balance)})'),
          _buildStatRow(
              'Nghèo nhất',
              '${worstPlayer.name} (${BetModel.formatMoney(worstPlayer.balance)})'),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _profitText(Player player) {
    final diff = player.balance - 200000;
    if (diff >= 0) {
      return '🧧 +${BetModel.formatMoney(diff)} VND';
    } else {
      return '💣️ -${BetModel.formatMoney(-diff)} VND';
    }
  }
}
