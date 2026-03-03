import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class YearView extends StatelessWidget {
  final bool isDark;
  const YearView({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heatmap Card
          _buildHeatmapCard(),
          const SizedBox(height: 32),

          // Months Grid
          _buildMonthsGrid(),
          const SizedBox(height: 32),

          // Yearly Summary
          Text(
            'YILLIK ÖZET',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppColors.lightSubtle,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.description_rounded,
                  value: '124',
                  label: 'Paylaşılan Notlar',
                  iconColor: AppColors.lightPrimary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '14g',
                  label: 'En Uzun Seri',
                  iconColor: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildHeatmapCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'AKADEMİK AKTİVİTE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppColors.lightHeading,
                ),
              ),
              Text(
                'Toplam: 482 Çalışma Saati',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightSubtle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Heatmap Grid (Simplified)
          Wrap(
            spacing: 3,
            runSpacing: 3,
            children: List.generate(104, (index) {
              return Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _getHeatmapColor(index),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildLegendItem(AppColors.lightPrimary, 'Yüksek'),
                  const SizedBox(width: 8),
                  _buildLegendItem(AppColors.lightBorder, 'Düşük'),
                ],
              ),
              const Text(
                'Oca – Ara 2024',
                style: TextStyle(fontSize: 10, color: AppColors.lightSubtle),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getHeatmapColor(int index) {
    final levels = [
      AppColors.lightSurface,
      AppColors.lightPrimary.withOpacity(0.1),
      AppColors.lightPrimary.withOpacity(0.3),
      AppColors.lightPrimary.withOpacity(0.6),
      AppColors.lightPrimary,
    ];
    // Randomish distribution for demo
    final val = (index * 7 + 3) % 5;
    return levels[val];
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.lightSubtle),
        ),
      ],
    );
  }

  Widget _buildMonthsGrid() {
    final months = [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Text(
              months[index].toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.lightSubtle,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemCount: 28,
                itemBuilder: (context, i) {
                  return Container(
                    decoration: BoxDecoration(
                      color: (i + index) % 5 == 0
                          ? AppColors.lightPrimary.withOpacity(0.4)
                          : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String value,
    required String label,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }
}
