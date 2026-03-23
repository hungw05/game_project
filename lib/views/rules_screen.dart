import 'package:flutter/material.dart';
import '../domain/models/dice_item.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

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
                          '📖 Luật Chơi',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 36),
                  ],
                ),
              ),

              // Rules content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(
                        '🐎 Giới thiệu – Xuân Mã Đáo',
                        'Xuân Mã Đáo là trò chơi đặc biệt đón đầu xuân năm mới cho tết Bính Ngọ. '
                            'Trò chơi sử dụng 3 viên xúc xắc đặc biệt với 6 mặt '
                            'tương ứng 6 biểu tượng đặc trưng cho ngày Tết.',
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        '6 Biểu tượng Tết',
                        null,
                        child: _buildSymbolGrid(),
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        'Cách đặt cược',
                        '1. Chọn mệnh giá chip cược (10K → 500K)\n'
                            '2. Nhấn vào biểu tượng muốn đặt\n'
                            '3. Mỗi lần nhấn sẽ thêm 1 chip vào ô đó\n'
                            '4. Giữ lâu (long press) để bỏ cược khỏi ô\n'
                            '5. Có thể đặt cược nhiều ô cùng lúc',
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        'Cách tính thưởng',
                        'Sau khi lắc, 3 viên xúc xắc sẽ cho ra kết quả:\n\n'
                            '• Nếu 1 viên trùng với ô bạn đặt → Thắng 1:1\n'
                            '  (Nhận lại tiền cược + tiền thắng bằng tiền cược)\n\n'
                            '• Nếu 2 viên trùng → Thắng 2:1\n'
                            '  (Nhận lại tiền cược + gấp đôi tiền cược)\n\n'
                            '• Nếu 3 viên trùng → Thắng 3:1\n'
                            '  (Nhận lại tiền cược + gấp 3 tiền cược)\n\n'
                            '• Nếu không trùng → Mất tiền cược',
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        '🐎 Combo đặc biệt',
                        '🐎🐎🐎 Mã Đáo Thành Công\n'
                            '• Khi 3 viên xúc xắc đều ra Ngựa\n'
                            '• Tiền cược vào Ngựa được thưởng x6!\n'
                            '• Đây là combo mạnh nhất trong game\n\n'
                            '🐎🐎🎇 Combo Tết\n'
                            '• Khi ra 2 Ngựa + 1 Pháo hoa\n'
                            '• Tổng thưởng được cộng thêm 50% bonus\n'
                            '• Ví dụ: thắng 100K → nhận 150K',
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        'Ví dụ',
                        'Bạn đặt 50K vào Ngựa 🐎\n\n'
                            '• Kết quả: 🐎🧧🟩 → 1 Ngựa trùng\n'
                            '  Bạn nhận: 50K + 50K = 100K\n\n'
                            '• Kết quả: 🐎🐎🍀 → 2 Ngựa trùng\n'
                            '  Bạn nhận: 50K + 100K = 150K\n\n'
                            '• Kết quả: 🐎🐎🐎 → Mã Đáo Thành Công!\n'
                            '  Bạn nhận: 50K × 6 = 300K 🎊\n\n'
                            '• Kết quả: 🧧🟩🍀 → Không trùng\n'
                            '  Bạn mất 50K',
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        '🏇 Đường Đua Xuân',
                        '• Mỗi lần bạn thắng cược → ngựa tiến 1 bước\n'
                            '• Dùng vật phẩm Tăng tốc ⚡ → tiến thêm 2 bước\n'
                            '• Khi ngựa về đích (10 bước) → nhận Lì xì lớn 100K!\n'
                            '• Khi thắng, có 30% cơ hội nhận vật phẩm:\n'
                            '  🌾 Cỏ vàng: +1 bước bonus\n'
                            '  ⚡ Tăng tốc: +2 bước bonus\n'
                            '• Nhấn vào vật phẩm trong túi đồ để kích hoạt',
                      ),

                      const SizedBox(height: 16),

                      _buildSection(
                        'Mẹo chơi',
                        '• Đặt cược vào Ngựa 🐎 để có cơ hội kích hoạt combo\n'
                            '• Kết hợp cược Ngựa + Pháo hoa để tăng cơ hội Combo Tết\n'
                            '• Chia nhỏ cược vào nhiều ô để tăng cơ hội thắng\n'
                            '• Dùng vật phẩm Tăng tốc khi gần về đích\n'
                            '• Đây là trò chơi may mắn, hãy chơi vui vẻ! 🧧',
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String? content, {Widget? child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (content != null)
            Text(
              content,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ?child,
        ],
      ),
    );
  }

  Widget _buildSymbolGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.2,
      children: DiceType.values.map((type) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              type.hasImage
                  ? Image.asset(type.imagePath!, width: 28, height: 28, fit: BoxFit.contain)
                  : Text(type.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(
                type.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
