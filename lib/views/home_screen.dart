import 'package:flutter/material.dart';
import 'game_screen.dart';
import 'multiplayer_setup_screen.dart';
import 'rules_screen.dart';
import 'history_screen.dart';
import 'race_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
            child: Column(
              children: [
                const SizedBox(height: 30),

                // Decorative top
                _buildDecorativeHeader(),

                const SizedBox(height: 20),

                // Title
                _buildTitle(),

                const SizedBox(height: 10),

                // Dice display
                _buildDiceDisplay(),

                const SizedBox(height: 30),

                // Menu buttons
                _buildMenuButton(
                  context,
                  icon: Icons.casino_rounded,
                  label: '🐎  Chơi Ngay',
                  colors: [const Color(0xFFFFD700), const Color(0xFFFFA000)],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  ),
                ),

                const SizedBox(height: 16),

                _buildMenuButton(
                  context,
                  icon: Icons.people_rounded,
                  label: '🎮  Chơi Nhiều Người',
                  colors: [const Color(0xFF7B1FA2), const Color(0xFF9C27B0)],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MultiplayerSetupScreen()),
                  ),
                ),

                const SizedBox(height: 16),

                _buildMenuButton(
                  context,
                  icon: Icons.emoji_events_rounded,
                  label: '🏇  Đường Đua Xuân',
                  colors: [const Color(0xFFEC4899), const Color(0xFFE53935)],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RaceScreen()),
                  ),
                ),

                const SizedBox(height: 16),

                _buildMenuButton(
                  context,
                  icon: Icons.menu_book_rounded,
                  label: '🎰  Luật Chơi',
                  colors: [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RulesScreen()),
                  ),
                ),

                const SizedBox(height: 16),

                _buildMenuButton(
                  context,
                  icon: Icons.history_rounded,
                  label: '📜  Lịch Sử Cược',
                  colors: [const Color(0xFF2196F3), const Color(0xFF1565C0)],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  ),
                ),

                const SizedBox(height: 40),

                // Footer
                Text(
                  '🧧 Chúc Mừng Năm Mới 🧧',
                  style: TextStyle(
                    color: const Color(0xFFFFD700).withOpacity(0.8),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Tết 2026 • Xuân Mã Đáo',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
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

  Widget _buildDecorativeHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/banh_chung.png', width: 30, height: 30),
        const SizedBox(width: 10),
        Text('🌸', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 10),
        Text('🧨', style: TextStyle(fontSize: 28)),
        const SizedBox(width: 10),
        Text('🌸', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 10),
        Image.asset('assets/images/banh_chung.png', width: 30, height: 30),
      ],
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFF8DC), Color(0xFFFFD700)],
          ).createShader(bounds),
          child: const Text(
            'XUÂN MÃ',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 6,
              shadows: [
                Shadow(
                  color: Color(0x80000000),
                  offset: Offset(3, 3),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFF8DC), Color(0xFFFFD700)],
          ).createShader(bounds),
          child: const Text(
            'ĐÁO',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 8,
              shadows: [
                Shadow(
                  color: Color(0x80000000),
                  offset: Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDiceDisplay() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildDiceFace('🐎'),
          const SizedBox(width: 8),
          _buildDiceFace('🧧'),
          const SizedBox(width: 8),
          _buildDiceFace(null, imagePath: 'assets/images/banh_chung.png'),
        ],
      ),
    );
  }

  Widget _buildDiceFace(String? emoji, {String? imagePath}) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Center(
        child: imagePath != null
            ? Image.asset(imagePath, width: 38, height: 38, fit: BoxFit.contain)
            : Text(emoji!, style: const TextStyle(fontSize: 38)),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: colors[0].withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
