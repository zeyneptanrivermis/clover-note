import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem('24', 'NOTLAR'),
        _buildContainer(), // Divider
        _buildStatItem('1.2b', 'TAKİPÇİ'),
        _buildContainer(), // Divider
        _buildStatItem('300', 'TAKİP'),
      ],
    );
  }

  Widget _buildContainer() {
      return Container(
          height: 40,
          width: 1,
          color: AppColors.borderColor.withOpacity(0.5),
      );
  }

  Widget _buildStatItem(String value, String label) {
    return Container(
       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
       decoration: BoxDecoration(
           color: AppColors.bgDarkSecondary,
           borderRadius: BorderRadius.circular(16),
           border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
       ),
       child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
