import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../pages/wrapped_story_page.dart';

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

          // Yearly Summary
          Text(
            'YILLIK Ã–ZET',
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
                  label: 'PaylaÅŸÄ±lan Notlar',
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
          const SizedBox(height: 32),

          // Wrapped Banner
          _buildWrappedBanner(context),
          const SizedBox(height: 32),

          // Months Grid
          _buildMonthsGrid(),
          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildWrappedBanner(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const WrappedStoryPage()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isDark 
                ? [AppColors.darkPrimary, const Color(0xFF2C432C)] 
                : [AppColors.lightPrimary, const Color(0xFFa2d1a2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? AppColors.black.withOpacity(0.3) : AppColors.lightPrimary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2025 Wrapped',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'GeÃ§en yÄ±lki akademik Ã¶zetini gÃ¶r!',
                    style: TextStyle(
                      color: AppColors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeatmapCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.white.withOpacity(0.03) : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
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
                'AKADEMÄ°K AKTÄ°VÄ°TE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppColors.lightHeading,
                ),
              ),
              Text(
                'Toplam: 482 Ã‡alÄ±ÅŸma Saati',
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
                  _buildLegendItem(AppColors.lightPrimary, 'YÃ¼ksek'),
                  const SizedBox(width: 8),
                  _buildLegendItem(AppColors.lightBorder, 'DÃ¼ÅŸÃ¼k'),
                ],
              ),
              const Text(
                'Oca â€“ Ara 2024',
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
      'Åub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'AÄŸu',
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
        color: isDark ? AppColors.white.withOpacity(0.03) : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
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
              color: isDark ? AppColors.white : AppColors.lightHeading,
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









