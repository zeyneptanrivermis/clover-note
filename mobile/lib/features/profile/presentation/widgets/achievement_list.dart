import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AchievementList extends StatelessWidget {
  const AchievementList({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
            _buildAchievementItem(Icons.verified_user, 'En İyi\nKatılımcı', const Color(0xFFF59E0B)),
            const SizedBox(width: 16),
            _buildAchievementItem(Icons.auto_awesome, 'Not\nUstası', const Color(0xFF3B82F6)),
            const SizedBox(width: 16),
            _buildAchievementItem(Icons.bolt, 'Erken\nKuş', const Color(0xFF10B981)),
            const SizedBox(width: 16),
            _buildAchievementItem(Icons.menu_book, 'Onaylı\nBilgin', const Color(0xFF8B5CF6)),
            const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildAchievementItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgDarkSecondary,
            border: Border.all(color: color, width: 2),
            boxShadow: [
                BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 10,
            height: 1.2,
            fontWeight: FontWeight.bold
          ),
        ),
      ],
    );
  }
}
