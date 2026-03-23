import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_view_model.dart';
import '../domain/models/bet_model.dart';
import '../domain/models/race_model.dart';

class RaceScreen extends StatelessWidget {
  const RaceScreen({super.key});

  // Spring theme colors
  static const _bgGradient = [
    Color(0xFFFFF5F5), // very light pink
    Color(0xFFFFE8EC), // light rose
    Color(0xFFFFD6DE), // misty rose
    Color(0xFFFFC8D4), // pink
  ];
  static const _accentGold = Color(0xFFD4A017);
  static const _accentRed = Color(0xFFC62828);
  static const _textDark = Color(0xFF3E2723);
  static const _textMedium = Color(0xFF5D4037);
  static const _cardBorder = Color(0x33C62828);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();

    // Show reward snackbar when check-in completes
    if (vm.lastCheckInRewardMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Text('🎁 ', style: TextStyle(fontSize: 20)),
                Expanded(
                  child: Text(
                    vm.lastCheckInRewardMessage!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        vm.clearCheckInRewardMessage();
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
            colors: _bgGradient,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Top bar
                _buildTopBar(context),

                const SizedBox(height: 12),

                // Daily check-in section
                _buildCheckInSection(context, vm),

                const SizedBox(height: 16),

                // Race track visual
                _buildRaceTrack(context, vm),

                const SizedBox(height: 20),

                // Race stats
                _buildRaceStats(vm),

                const SizedBox(height: 20),

                // Inventory
                _buildInventory(vm),

                const SizedBox(height: 20),

                // Info text
                _buildInfoCard(),

                const SizedBox(height: 16),

                // Reset race button
                if (vm.raceFinished)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: GestureDetector(
                      onTap: () => vm.resetRace(),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFC62828), Color(0xFFE53935)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFC62828).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🏇 Chạy Đua Lại',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _accentRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _accentRed.withOpacity(0.2)),
              ),
              child: Icon(Icons.arrow_back_ios_new,
                  color: _accentRed, size: 20),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                '🏇 Đường Đua Xuân',
                style: TextStyle(
                  color: _accentRed,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  // ───────────── Daily Check-in Section ─────────────
  Widget _buildCheckInSection(BuildContext context, GameViewModel vm) {
    final streak = vm.checkInStreak;
    final canCheck = vm.canCheckIn;

    final dayRewards = [
      '10K', '10K', '10K\n+🌾', '10K\n+🌾', '20K\n+⚡', '20K\n+⚡', '50K\n+🎁',
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF0F0), Color(0xFFFFE0E6)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accentRed.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: _accentRed.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎁', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                'Điểm Danh Nhận Quà',
                style: TextStyle(
                  color: _accentRed,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 7-day circles
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(7, (i) {
              final dayNum = i + 1;
              final isCompleted = dayNum <= streak;
              final isCurrent = dayNum == streak + 1;

              return Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isCompleted
                          ? const LinearGradient(
                              colors: [Color(0xFFC62828), Color(0xFFE53935)],
                            )
                          : null,
                      color: isCompleted ? null : Colors.white,
                      border: Border.all(
                        color: isCurrent
                            ? _accentGold
                            : isCompleted
                                ? Colors.transparent
                                : _accentRed.withOpacity(0.2),
                        width: isCurrent ? 2.5 : 1.5,
                      ),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: _accentGold.withOpacity(0.3),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Text('✅',
                              style: TextStyle(fontSize: 18))
                          : Text(
                              '$dayNum',
                              style: TextStyle(
                                color: isCurrent
                                    ? _accentGold
                                    : _textMedium.withOpacity(0.5),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dayRewards[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isCompleted ? _accentRed : _textMedium.withOpacity(0.5),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 14),

          // Check-in button
          GestureDetector(
            onTap: canCheck ? () => vm.checkIn() : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: canCheck
                    ? const LinearGradient(
                        colors: [Color(0xFFC62828), Color(0xFFE53935)],
                      )
                    : null,
                color: canCheck ? null : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(14),
                boxShadow: canCheck
                    ? [
                        BoxShadow(
                          color: _accentRed.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  canCheck ? '🧧 Điểm danh hôm nay!' : '✅ Đã điểm danh hôm nay',
                  style: TextStyle(
                    color: canCheck ? Colors.white : Colors.grey.shade600,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRaceTrack(BuildContext context, GameViewModel vm) {
    final progress = vm.racePosition / vm.raceTrackLength;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: vm.raceFinished
              ? _accentGold
              : _accentRed.withOpacity(0.2),
          width: vm.raceFinished ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accentRed.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Track labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🏁 Xuất phát',
                  style: TextStyle(
                    color: _textMedium.withOpacity(0.6),
                    fontSize: 12,
                  )),
              Text('🧧 Đích',
                  style: TextStyle(
                    color: _textMedium.withOpacity(0.6),
                    fontSize: 12,
                  )),
            ],
          ),
          const SizedBox(height: 10),

          // Track with steps
          SizedBox(
            height: 50,
            child: Stack(
              children: [
                // Track background
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0E0),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: _accentRed.withOpacity(0.15),
                    ),
                  ),
                ),
                // Step indicators
                Positioned.fill(
                  child: Row(
                    children: List.generate(vm.raceTrackLength + 1, (i) {
                      final isReached = i <= vm.racePosition;
                      return Expanded(
                        child: Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isReached
                                  ? _accentRed
                                  : _accentRed.withOpacity(0.2),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                // Progress bar
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  widthFactor: progress.clamp(0.03, 1.0),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: vm.raceFinished
                            ? [const Color(0xFFD4A017), const Color(0xFFFFC107)]
                            : [const Color(0xFFC62828), const Color(0xFFEF5350)],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                ),
                // Horse
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  left: (MediaQuery.of(context).size.width - 80) *
                      progress.clamp(0.0, 0.88),
                  top: 6,
                  child: const Text(
                    '🐎',
                    style: TextStyle(fontSize: 32),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Position text
          Text(
            vm.raceFinished
                ? '🎊 Ngựa đã về đích! Nhận Lì xì 100,000 VND! 🎊'
                : 'Vị trí: ${vm.racePosition} / ${vm.raceTrackLength}',
            style: TextStyle(
              color: vm.raceFinished ? _accentGold : _textDark,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRaceStats(GameViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: _accentRed.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            '📍 Vị trí',
            '${vm.racePosition}/${vm.raceTrackLength}',
            _textDark,
          ),
          _buildStatItem(
            '🎒 Vật phẩm',
            '${vm.inventory.length}',
            _accentRed,
          ),
          _buildStatItem(
            '💰 Số dư',
            BetModel.formatMoney(vm.balance),
            const Color(0xFF2E7D32),
          ),
          _buildStatItem(
            '⚡ Boost',
            vm.boostActiveNextRound ? 'ON' : 'OFF',
            vm.boostActiveNextRound ? _accentGold : _textMedium.withOpacity(0.4),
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
            color: _textMedium.withOpacity(0.6),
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

  Widget _buildInventory(GameViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: _accentRed.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎒 Túi đồ',
            style: TextStyle(
              color: _accentRed,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (vm.inventory.isEmpty)
            Center(
              child: Text(
                'Chưa có vật phẩm nào\nThắng cược hoặc điểm danh để nhận!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _textMedium.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: vm.inventory.map((item) {
                return GestureDetector(
                  onTap: () => vm.useItem(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: item == RaceItem.coVang
                            ? [const Color(0xFF2E7D32), const Color(0xFF4CAF50)]
                            : [const Color(0xFFE65100), const Color(0xFFFF9800)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _accentGold.withOpacity(0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(item.emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '+${item.bonusSteps} bước',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _accentRed.withOpacity(0.15),
          ),
        ),
        child: Column(
          children: [
            Text(
              '💡 Cách chơi',
              style: TextStyle(
                color: _accentRed,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mỗi lần thắng cược → ngựa tiến 1 bước\n'
              'Dùng vật phẩm để tăng tốc\n'
              'Về đích → nhận Lì xì lớn 100,000 VND! 🧧',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textMedium.withOpacity(0.8),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedFractionallySizedBox extends StatelessWidget {
  final Duration duration;
  final Curve curve;
  final double widthFactor;
  final Widget child;

  const AnimatedFractionallySizedBox({
    super.key,
    required this.duration,
    required this.curve,
    required this.widthFactor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widthFactor),
      duration: duration,
      curve: curve,
      builder: (context, value, child) {
        return FractionallySizedBox(
          widthFactor: value,
          alignment: Alignment.centerLeft,
          child: child,
        );
      },
      child: child,
    );
  }
}
